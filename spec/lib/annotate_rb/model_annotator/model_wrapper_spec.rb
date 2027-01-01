# frozen_string_literal: true

RSpec.describe AnnotateRb::ModelAnnotator::ModelWrapper do
  include AnnotateTestHelpers

  describe "#columns" do
    subject { described_class.new(*args).columns }
    let(:args) { [klass, options] }

    let(:klass) do
      mock_class(:users,
        :id,
        [
          id_column,
          name_column
        ])
    end
    let(:id_column) { mock_column("id", :integer) }
    let(:name_column) { mock_column("name", :string, limit: 50) }

    context "with options[:ignore_columns]" do
      let(:options) { AnnotateRb::Options.new({ignore_columns: "(id|updated_at|created_at)"}) }

      it "should filter the columns set in option[:ignore_columns]" do
        is_expected.to contain_exactly(name_column)
      end
    end

    context "when the model is translated with globalize" do
      let(:options) { AnnotateRb::Options.new({}) }
      let(:klass) do
        mock_class(:posts, :id, [id_column]).tap do |mock_klass|
          allow(mock_klass).to receive_messages(
            name: "SponsoredPost",
            translation_class: double("SponsoredPost::Translation", columns: translation_columns),
            translation_options: {foreign_key: foreign_key}
          )
        end
      end
      let(:title_column) { mock_column("title", :string) }

      context "when the foreign key does not match the class name, e.g. for an STI subclass" do
        let(:foreign_key) { "post_id" }
        let(:translation_columns) { [mock_column("post_id", :integer), mock_column("locale", :string), title_column] }

        it "adds the translated columns without the foreign key" do
          is_expected.to contain_exactly(id_column, title_column)
        end
      end

      context "when the foreign key is composite" do
        let(:foreign_key) { [:tenant_id, :post_id] }
        let(:translation_columns) do
          [mock_column("tenant_id", :integer), mock_column("post_id", :integer), mock_column("locale", :string), title_column]
        end

        it "adds the translated columns without any of the foreign key columns" do
          is_expected.to contain_exactly(id_column, title_column)
        end
      end
    end

    context "when the model defines translation_class without globalize" do
      let(:options) { AnnotateRb::Options.new({}) }
      let(:klass) do
        mock_class(:posts, :id, [id_column]).tap do |mock_klass|
          allow(mock_klass).to receive_messages(
            name: "Post",
            translation_class: double("Post::Translation", columns: [mock_column("post_id", :integer), title_column])
          )
        end
      end
      let(:title_column) { mock_column("title", :string) }

      it "adds the translated columns without the foreign key derived from the class name" do
        is_expected.to contain_exactly(id_column, title_column)
      end
    end
  end

  describe "#column_defaults" do
    subject { described_class.new(klass, AnnotateRb::Options.new).column_defaults }

    let(:klass) do
      mock_class(:users, :id, [id_column, count_column, name_column])
    end
    let(:id_column) { mock_column("id", :integer) }
    let(:count_column) { mock_column("count", :integer, default: 0) }
    let(:name_column) { mock_column("name", :string, default: "guest") }

    it "returns defaults matching the DB schema" do
      is_expected.to eq("id" => nil, "count" => 0, "name" => "guest")
    end

    context "when the model overrides defaults via `attribute :foo, default: X`" do
      before do
        # An attribute override replaces both the cast value and the raw
        # default, so we detect the mismatch and fall back to the schema value.
        allow(klass).to receive(:column_defaults).and_return(
          "id" => nil, "count" => 999, "name" => "overridden"
        )
        allow(klass).to receive(:_default_attributes).and_return(
          "id" => double("Attribute", value_before_type_cast: nil),
          "count" => double("Attribute", value_before_type_cast: 999),
          "name" => double("Attribute", value_before_type_cast: "overridden")
        )
      end

      it "returns the DB schema defaults, not the attribute overrides" do
        is_expected.to eq("id" => nil, "count" => 0, "name" => "guest")
      end
    end

    context "when a column is missing from `column_defaults` (e.g. an ignored column)" do
      let(:klass) do
        mock_class(:users, :id, [id_column, count_column, name_column, archived_column])
      end
      let(:archived_column) { mock_column("archived", :boolean, default: false) }

      before do
        allow(klass).to receive(:column_defaults).and_return(
          "id" => nil, "count" => 0, "name" => "guest"
        )
      end

      it "falls back to the DB schema default" do
        expect(subject["archived"]).to eq(false)
      end

      it "keeps the defaults of the other columns" do
        is_expected.to include("id" => nil, "count" => 0, "name" => "guest")
      end
    end

    context "when a column is backed by an enum" do
      subject { described_class.new(klass, AnnotateRb::Options.from(options)).column_defaults }

      let(:options) { {} }
      let(:klass) do
        mock_class(:users, :id, [id_column, count_column, name_column, status_column])
      end
      let(:status_column) { mock_column("status", :integer, default: 0) }

      before do
        # The enum attribute type casts the raw DB default `0` into its label.
        # The raw default is untouched, so this is not an attribute override.
        allow(klass).to receive(:column_defaults).and_return(
          "id" => nil, "count" => 0, "name" => "guest", "status" => "idnow"
        )
        allow(klass).to receive(:defined_enums).and_return("status" => {"idnow" => 0})
      end

      it "returns the enum label, not the raw integer" do
        expect(subject["status"]).to eq("idnow")
      end

      context "with options[:enum_default_format] set to `raw`" do
        let(:options) { {enum_default_format: :raw} }

        it "returns the raw value" do
          expect(subject["status"]).to eq(0)
        end
      end

      context "with options[:enum_default_format] set to `both`" do
        let(:options) { {enum_default_format: :both} }

        it "returns the raw value and the label" do
          expect(subject["status"]).to eq(
            AnnotateRb::ModelAnnotator::ColumnAnnotation::EnumDefault.new(0, "idnow")
          )
        end
      end

      context "when the enum is backed by strings" do
        let(:options) { {enum_default_format: :both} }
        let(:status_column) { mock_column("status", :string, default: "idnow") }

        it "returns the label, since the raw value is the same" do
          expect(subject["status"]).to eq("idnow")
        end
      end

      context "when the enum declares a Rails-side default" do
        # `enum :status, {"idnow" => 0}, default: :idnow` registers an attribute
        # default, so the raw default is the label rather than the DB value. The
        # DB schema default is unchanged, so the annotation should still show the
        # label.
        before do
          allow(klass).to receive(:_default_attributes).and_return(
            "id" => double("Attribute", value_before_type_cast: nil),
            "count" => double("Attribute", value_before_type_cast: 0),
            "name" => double("Attribute", value_before_type_cast: "guest"),
            "status" => double("Attribute", value_before_type_cast: :idnow)
          )
        end

        it "returns the enum label, not the raw integer" do
          expect(subject["status"]).to eq("idnow")
        end

        context "with options[:enum_default_format] set to `raw`" do
          let(:options) { {enum_default_format: :raw} }

          it "returns the raw value" do
            expect(subject["status"]).to eq(0)
          end
        end
      end
    end

    context "when a column is backed by enumerize" do
      subject { described_class.new(klass, AnnotateRb::Options.from(options)).column_defaults }

      let(:options) { {} }
      let(:klass) do
        mock_class(:users, :id, [id_column, count_column, name_column, category_column])
      end
      let(:category_column) { mock_column("category", :integer, default: 0) }
      let(:enumerize_default) { nil }

      before do
        allow(klass).to receive(:column_defaults).and_return(
          "id" => nil, "count" => 0, "name" => "guest", "category" => enumerize_default
        )
        allow(klass).to receive(:enumerized_attributes).and_return(
          "category" => double("Enumerize::Attribute")
        )
      end

      it "returns the raw DB default when it is not an enumerize value" do
        expect(subject["category"]).to eq(0)
      end

      context "when the DB default is an enumerize value" do
        let(:enumerize_default) { "none" }

        it "returns the enumerize label" do
          expect(subject["category"]).to eq("none")
        end

        context "with options[:enum_default_format] set to `raw`" do
          let(:options) { {enum_default_format: :raw} }

          it "returns the raw value" do
            expect(subject["category"]).to eq(0)
          end
        end
      end
    end

    context "when a column has a default function" do
      let(:name_column) do
        mock_column("name", :string, default: "gen_random_uuid()", default_function: "gen_random_uuid()")
      end

      before do
        # Rails would populate `column_defaults` with `nil` for default_function
        # columns; simulate that so schema comparison succeeds.
        allow(klass).to receive(:column_defaults).and_return(
          "id" => nil, "count" => 0, "name" => nil
        )
      end

      it "returns nil for that column" do
        expect(subject["name"]).to be_nil
      end
    end
  end

  describe "#max_schema_info_width" do
    subject { described_class.new(*args).max_schema_info_width }

    let(:args) { [klass, options] }
    let(:klass) do
      mock_class(:users,
        :id,
        [
          id_column,
          name_column
        ])
    end
    let(:id_column) { mock_column("id", :integer, comment: "") }
    let(:name_column) { mock_column("name", :string, comment: "[is commented]") }

    context "with options[:with_comment] and options[:with_column_comments] are true" do
      let(:options) do
        AnnotateRb::Options.new({
          with_comment: true,
          with_column_comments: true,
          format_rdoc: format_rdoc_option
        })
      end
      let(:with_comments_lentgh) { 2 }
      let(:rdoc_length) { options[:format_rdoc] ? 5 : 1 }
      let(:expect_length) { name_column.name.length + name_column.comment.length + with_comments_lentgh + rdoc_length }

      context "with options[:format_rdoc]" do
        let!(:format_rdoc_option) { true }

        it "should return the max width including the length of the comments and the length of the rdoc" do
          is_expected.to eq(expect_length)
        end
      end

      context "with options[:format_rdoc] is false" do
        let!(:format_rdoc_option) { false }

        it "should return the max width including the length of the comments" do
          is_expected.to eq(expect_length)
        end
      end
    end

    context "with options[:with_column_comments] is false" do
      let(:options) do
        AnnotateRb::Options.new({
          with_comment: true,
          with_column_comments: false,
          format_rdoc: format_rdoc_option
        })
      end
      let(:rdoc_length) { options[:format_rdoc] ? 5 : 1 }
      let(:expect_length) { name_column.name.length + rdoc_length }

      context "with options[:format_rdoc]" do
        let!(:format_rdoc_option) { true }

        it "should return the max width including the length of the rdoc" do
          is_expected.to eq(expect_length)
        end
      end

      context "with options[:format_rdoc] is false" do
        let!(:format_rdoc_option) { false }

        it "should return the max width" do
          is_expected.to eq(expect_length)
        end
      end
    end
  end

  describe "#enum_types" do
    subject { described_class.new(klass, options).enum_types }

    let(:options) { AnnotateRb::Options.new }
    let(:id_column) { mock_column("id", :integer) }
    let(:status_column) { mock_column("status", :enum, sql_type: "order_status") }

    context "when connection supports enum_types" do
      let(:klass) do
        connection = mock_connection([], [], [], enum_types: [
          ["order_status", ["pending", "shipped", "delivered"]]
        ])
        mock_class_with_custom_connection(:orders, :id, [id_column, status_column], connection)
      end

      it "returns the enum types" do
        is_expected.to eq([["order_status", ["pending", "shipped", "delivered"]]])
      end
    end

    context "when connection returns enum values as comma-separated strings" do
      let(:klass) do
        connection = mock_connection([], [], [], enum_types: [
          ["order_status", "pending,shipped,delivered"]
        ])
        mock_class_with_custom_connection(:orders, :id, [id_column, status_column], connection)
      end

      it "normalizes values to arrays" do
        is_expected.to eq([["order_status", ["pending", "shipped", "delivered"]]])
      end
    end

    context "when connection does not support enum_types" do
      let(:klass) do
        mock_class(:orders, :id, [id_column, status_column])
      end

      it "returns an empty array" do
        is_expected.to eq([])
      end
    end

    context "when enum_types raises ActiveRecord::StatementInvalid" do
      let(:klass) do
        connection = mock_connection([], [], [])
        allow(connection).to receive(:respond_to?).with(:enum_types).and_return(true)
        allow(connection).to receive(:enum_types).and_raise(ActiveRecord::StatementInvalid, "not supported")
        mock_class_with_custom_connection(:orders, :id, [id_column, status_column], connection)
      end

      it "returns an empty array" do
        is_expected.to eq([])
      end
    end
  end

  describe "#retrieve_indexes_from_table" do
    subject { described_class.new(*args).retrieve_indexes_from_table }
    let(:args) { [klass, options] }

    let(:klass) do
      mock_class(
        table_name,
        :id,
        [
          id_column,
          name_column
        ],
        [
          index
        ]
      )
    end

    let(:table_name) { :users }
    let(:table_name_prefix) { nil }

    let(:id_column) { mock_column("id", :integer) }
    let(:name_column) { mock_column("name", :string, limit: 50) }

    let(:index) { mock_index("index_users_on_name") }
    let(:options) { AnnotateRb::Options.new }

    before do
      allow(klass).to receive(:table_name_prefix).and_return(table_name_prefix)
    end

    it "should return the indexes from the table" do
      is_expected.to contain_exactly(index)
    end

    context "when indexes not found and table_name_prefix is specified" do
      let(:table_name) { "prefix_users" }
      let(:table_name_prefix) { "prefix_" }

      before do
        allow(klass.connection).to receive(:indexes).with(table_name).and_return([])
      end

      it "should try to search indexes in table_name without prefix" do
        expect(subject).to contain_exactly(index)
        expect(klass.connection).to have_received(:indexes).with("users")
      end

      context "when table_name_prefix specified as symbol" do
        let(:table_name_prefix) { :prefix_ }

        it "should correct works as for string" do
          expect(subject).to contain_exactly(index)
          expect(klass.connection).to have_received(:indexes).with("users")
        end
      end

      context "when indexes were not found and connection raises an ActiveRecord::StatementInvalid error" do
        before do
          allow(klass.connection).to receive(:indexes).with("users")
            .and_raise(ActiveRecord::StatementInvalid)
        end

        it "should rescue it with empty array" do
          expect(subject).to eq([])
        end
      end
    end
  end
end
