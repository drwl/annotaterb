# frozen_string_literal: true

RSpec.describe AnnotateRb::ModelAnnotator::AnnotatedFile::Generator do
  describe "#generate" do
    subject { described_class.new(*params).generate }

    let(:params) do
      [
        file_content,
        new_annotations,
        annotation_position,
        parser_klass,
        parsed_file,
        options
      ]
    end

    let(:file_content) do
      <<~FILE
        class User < ApplicationRecord
        end
      FILE
    end
    let(:new_annotations) do
      <<~ANNOTATIONS
        # == Schema Information
        #
        # Table name: users
        #
        #  id                     :bigint           not null, primary key
        #
      ANNOTATIONS
    end
    let(:annotation_position) { :position_in_class }
    let(:parser_klass) { AnnotateRb::ModelAnnotator::FileParser::CustomParser }
    let(:parsed_file) do
      AnnotateRb::ModelAnnotator::FileParser::ParsedFile.new(file_content, new_annotations, parser_klass, options).parse
    end

    context 'when position is "before"' do
      let(:options) { AnnotateRb::Options.new({position_in_class: "before"}) }

      let(:expected_content) do
        <<~CONTENT
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          class User < ApplicationRecord
          end
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context "when position is :before" do
      let(:options) { AnnotateRb::Options.new({position_in_class: :before}) }

      let(:expected_content) do
        <<~CONTENT
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          class User < ApplicationRecord
          end
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context 'when position is "top"' do
      let(:options) { AnnotateRb::Options.new({position_in_class: "top"}) }

      let(:expected_content) do
        <<~CONTENT
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          class User < ApplicationRecord
          end
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context "when position is :top" do
      let(:options) { AnnotateRb::Options.new({position_in_class: :top}) }

      let(:expected_content) do
        <<~CONTENT
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          class User < ApplicationRecord
          end
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context 'when position is "after"' do
      let(:options) { AnnotateRb::Options.new({position_in_class: "after"}) }

      let(:expected_content) do
        <<~CONTENT
          class User < ApplicationRecord
          end

          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context "when position is :after" do
      let(:options) { AnnotateRb::Options.new({position_in_class: :after}) }

      let(:expected_content) do
        <<~CONTENT
          class User < ApplicationRecord
          end

          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context 'when position is "bottom"' do
      let(:options) { AnnotateRb::Options.new({position_in_class: "bottom"}) }

      let(:expected_content) do
        <<~CONTENT
          class User < ApplicationRecord
          end

          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context "when position is :bottom" do
      let(:options) { AnnotateRb::Options.new({position_in_class: :bottom}) }

      let(:expected_content) do
        <<~CONTENT
          class User < ApplicationRecord
          end

          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context "when the :wrapper_open option is specified" do
      let(:options) { AnnotateRb::Options.new({position_in_class: "before", wrapper_open: "START"}) }

      let(:expected_content) do
        <<~CONTENT
          # START
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          class User < ApplicationRecord
          end
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context "when the :wrapper_close option is specified" do
      let(:options) { AnnotateRb::Options.new({position_in_class: "before", wrapper_close: "END"}) }

      let(:expected_content) do
        <<~CONTENT
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          # END
          class User < ApplicationRecord
          end
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context "when both :wrapper_open and :wrapper_close are specified" do
      let(:options) { AnnotateRb::Options.new({position_in_class: "before", wrapper_open: "START", wrapper_close: "END"}) }

      let(:expected_content) do
        <<~CONTENT
          # START
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          # END
          class User < ApplicationRecord
          end
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context "when file has magic comments" do
      let(:magic_comment) { "# encoding: UTF-8" }

      let(:file_content) do
        <<~FILE
          #{magic_comment}
          class User < ApplicationRecord
          end
        FILE
      end
      let(:new_annotations) do
        <<~ANNOTATIONS
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
        ANNOTATIONS
      end

      let(:options) { AnnotateRb::Options.new({position_in_class: "before"}) }

      let(:expected_content) do
        <<~CONTENT
          #{magic_comment}
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          class User < ApplicationRecord
          end
        CONTENT
      end

      it "returns the annotated file content with an empty line between magic comment and annotation" do
        is_expected.to eq(expected_content)
      end

      context "when there are multiple line breaks between magic comment and the annotation" do
        let(:file_content) do
          <<~FILE
            #{magic_comment}



            class User < ApplicationRecord
            end
          FILE
        end
        let(:new_annotations) do
          <<~ANNOTATIONS
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
          ANNOTATIONS
        end

        let(:expected_content) do
          <<~CONTENT
            #{magic_comment}



            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
            class User < ApplicationRecord
            end
          CONTENT
        end

        it "only preserves the empty linebreaks before the annotation" do
          is_expected.to eq(expected_content)
        end
      end

      context 'when there are multiple line breaks between magic comment and the annotation with position is "after"' do
        let(:file_content) do
          <<~FILE
            #{magic_comment}


            class User < ApplicationRecord
            end
          FILE
        end
        let(:new_annotations) do
          <<~ANNOTATIONS
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
          ANNOTATIONS
        end

        let(:options) { AnnotateRb::Options.new({position_in_class: "after"}) }

        let(:expected_content) do
          <<~CONTENT
            #{magic_comment}


            class User < ApplicationRecord
            end

            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
          CONTENT
        end

        it "does not change whitespace between magic comments and model file content" do
          is_expected.to eq(expected_content)
        end
      end
    end

    context 'when position is "before" for a FactoryBot factory' do
      let(:options) { AnnotateRb::Options.new({position_in_class: "before"}) }

      let(:file_content) do
        <<~FILE
          FactoryBot.define do
            factory :user do
              admin { false }
            end
          end
        FILE
      end

      let(:expected_content) do
        <<~CONTENT
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          FactoryBot.define do
            factory :user do
              admin { false }
            end
          end
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context 'when position is "before" for a FactoryBot factory after a require' do
      let(:options) { AnnotateRb::Options.new({position_in_class: "before"}) }

      let(:file_content) do
        <<~FILE
          require_relative "support/helper"

          FactoryBot.define do
            factory :user do
              admin { false }
            end
          end
        FILE
      end

      let(:expected_content) do
        <<~CONTENT
          require_relative "support/helper"

          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          FactoryBot.define do
            factory :user do
              admin { false }
            end
          end
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context 'when position is "after" for a FactoryBot factory' do
      let(:options) { AnnotateRb::Options.new({position_in_class: "after"}) }

      let(:file_content) do
        <<~FILE
          FactoryBot.define do
            factory :user do
              admin { false }
            end
          end
        FILE
      end

      let(:expected_content) do
        <<~CONTENT
          FactoryBot.define do
            factory :user do
              admin { false }
            end
          end

          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context 'when position is "before" for a Fabrication fabricator' do
      let(:options) { AnnotateRb::Options.new({position_in_class: "before"}) }

      let(:file_content) do
        <<~FILE
          Fabricator(:user) do
            name
            reminder_at { 1.day.from_now.iso8601 }
          end
        FILE
      end

      let(:expected_content) do
        <<~CONTENT
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
          Fabricator(:user) do
            name
            reminder_at { 1.day.from_now.iso8601 }
          end
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context 'when position is "after" for a Fabrication fabricator' do
      let(:options) { AnnotateRb::Options.new({position_in_class: "after"}) }

      let(:file_content) do
        <<~FILE
          Fabricator(:user) do
            name
            reminder_at { 1.day.from_now.iso8601 }
          end
        FILE
      end

      let(:expected_content) do
        <<~CONTENT
          Fabricator(:user) do
            name
            reminder_at { 1.day.from_now.iso8601 }
          end

          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
        CONTENT
      end

      it "returns the annotated file content" do
        is_expected.to eq(expected_content)
      end
    end

    context "when nested_position option is enabled" do
      context 'with position "before" and nested classes' do
        let(:file_content) do
          <<~FILE
            # frozen_string_literal: true

            module Collapsed
              class TestModel < ApplicationRecord
                def self.table_name_prefix
                  "collapsed_"
                end
              end
            end
          FILE
        end

        let(:options) { AnnotateRb::Options.new({position_in_class: "before", nested_position: true}) }

        let(:expected_content) do
          <<~CONTENT
            # frozen_string_literal: true

            module Collapsed
              # == Schema Information
              #
              # Table name: users
              #
              #  id                     :bigint           not null, primary key
              #
              class TestModel < ApplicationRecord
                def self.table_name_prefix
                  "collapsed_"
                end
              end
            end
          CONTENT
        end

        it "places annotation before the nested class, not at the file top" do
          is_expected.to eq(expected_content)
        end
      end

      context 'with position "before" and no nested_position option (default behavior)' do
        let(:file_content) do
          <<~FILE
            # frozen_string_literal: true

            module Collapsed
              class TestModel < ApplicationRecord
                def self.table_name_prefix
                  "collapsed_"
                end
              end
            end
          FILE
        end

        let(:options) { AnnotateRb::Options.new({position_in_class: "before", nested_position: false}) }

        let(:expected_content) do
          <<~CONTENT
            # frozen_string_literal: true

            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
            module Collapsed
              class TestModel < ApplicationRecord
                def self.table_name_prefix
                  "collapsed_"
                end
              end
            end
          CONTENT
        end

        it "places annotation at file top (before the module)" do
          is_expected.to eq(expected_content)
        end
      end

      context "with deeply nested classes" do
        let(:file_content) do
          <<~FILE
            module Level1
              module Level2
                module Level3
                  class DeeplyNestedModel < ApplicationRecord
                  end
                end
              end
            end
          FILE
        end

        let(:options) { AnnotateRb::Options.new({position_in_class: "before", nested_position: true}) }

        let(:expected_content) do
          <<~CONTENT
            module Level1
              module Level2
                module Level3
                  # == Schema Information
                  #
                  # Table name: users
                  #
                  #  id                     :bigint           not null, primary key
                  #
                  class DeeplyNestedModel < ApplicationRecord
                  end
                end
              end
            end
          CONTENT
        end

        it "places annotation before the most deeply nested class" do
          is_expected.to eq(expected_content)
        end
      end

      context "with multiple classes in the same file" do
        let(:file_content) do
          <<~FILE
            module Namespace
              class FirstModel < ApplicationRecord
              end

              class SecondModel < ApplicationRecord
              end
            end
          FILE
        end

        let(:options) { AnnotateRb::Options.new({position_in_class: "before", nested_position: true}) }

        let(:expected_content) do
          <<~CONTENT
            module Namespace
              class FirstModel < ApplicationRecord
              end

              # == Schema Information
              #
              # Table name: users
              #
              #  id                     :bigint           not null, primary key
              #
              class SecondModel < ApplicationRecord
              end
            end
          CONTENT
        end

        it "places annotation before the last class in the file" do
          is_expected.to eq(expected_content)
        end
      end

      context "with nested_position but no classes (only modules)" do
        let(:file_content) do
          <<~FILE
            module OnlyModule
              module AnotherModule
                # Just modules, no classes
              end
            end
          FILE
        end

        let(:options) { AnnotateRb::Options.new({position_in_class: "before", nested_position: true}) }

        let(:expected_content) do
          <<~CONTENT
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
            module OnlyModule
              module AnotherModule
                # Just modules, no classes
              end
            end
          CONTENT
        end

        it "falls back to placing annotation at file top when no classes are found" do
          is_expected.to eq(expected_content)
        end
      end
    end

    context 'when position is "before_doc"' do
      let(:options) { AnnotateRb::Options.new({position_in_class: "before_doc"}) }

      context "when class has no documentation comment" do
        let(:file_content) do
          <<~FILE
            class User < ApplicationRecord
            end
          FILE
        end

        let(:expected_content) do
          <<~CONTENT
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
            class User < ApplicationRecord
            end
          CONTENT
        end

        it "places annotation directly before the class (same as before)" do
          is_expected.to eq(expected_content)
        end
      end

      context "when class has a documentation comment" do
        let(:file_content) do
          <<~FILE
            # My doc about User
            class User < ApplicationRecord
            end
          FILE
        end

        let(:expected_content) do
          <<~CONTENT
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
            # My doc about User
            class User < ApplicationRecord
            end
          CONTENT
        end

        it "places annotation above the class doc, leaving the doc adjacent to the class" do
          is_expected.to eq(expected_content)
        end
      end

      context "when class has a multi-line documentation comment" do
        let(:file_content) do
          <<~FILE
            # First doc line
            # Second doc line
            # Third doc line
            class User < ApplicationRecord
            end
          FILE
        end

        let(:expected_content) do
          <<~CONTENT
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
            # First doc line
            # Second doc line
            # Third doc line
            class User < ApplicationRecord
            end
          CONTENT
        end

        it "preserves the entire contiguous comment block above the class" do
          is_expected.to eq(expected_content)
        end
      end

      context "when class has a magic comment but no class doc" do
        let(:file_content) do
          <<~FILE
            # frozen_string_literal: true
            class User < ApplicationRecord
            end
          FILE
        end

        let(:expected_content) do
          <<~CONTENT
            # frozen_string_literal: true
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
            class User < ApplicationRecord
            end
          CONTENT
        end

        it "treats magic comments as non-doc and inserts annotation between them and the class" do
          is_expected.to eq(expected_content)
        end
      end

      context "when class has a magic comment and a class doc adjacent to each other" do
        let(:file_content) do
          <<~FILE
            # frozen_string_literal: true
            # My doc about User
            class User < ApplicationRecord
            end
          FILE
        end

        let(:expected_content) do
          <<~CONTENT
            # frozen_string_literal: true
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
            # My doc about User
            class User < ApplicationRecord
            end
          CONTENT
        end

        it "inserts annotation between magic comment and class doc" do
          is_expected.to eq(expected_content)
        end
      end

      context "when there is an unrelated comment block separated from the class by a blank line" do
        let(:file_content) do
          <<~FILE
            # Top-level note

            # My doc about User
            class User < ApplicationRecord
            end
          FILE
        end

        let(:expected_content) do
          <<~CONTENT
            # Top-level note

            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
            # My doc about User
            class User < ApplicationRecord
            end
          CONTENT
        end

        it "treats blank-line separated comments as not class doc" do
          is_expected.to eq(expected_content)
        end
      end

      context "with nested_position and a class doc above the nested class" do
        let(:options) do
          AnnotateRb::Options.new({position_in_class: "before_doc", nested_position: true})
        end

        let(:file_content) do
          <<~FILE
            # frozen_string_literal: true

            module Collapsed
              # Doc about TestModel
              class TestModel < ApplicationRecord
              end
            end
          FILE
        end

        let(:expected_content) do
          <<~CONTENT
            # frozen_string_literal: true

            module Collapsed
              # == Schema Information
              #
              # Table name: users
              #
              #  id                     :bigint           not null, primary key
              #
              # Doc about TestModel
              class TestModel < ApplicationRecord
              end
            end
          CONTENT
        end

        it "preserves the doc adjacent to the nested class" do
          is_expected.to eq(expected_content)
        end
      end
    end

    context "when file is empty" do
      let(:file_content) { "" }
      let(:new_annotations) do
        <<~ANNOTATIONS
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
        ANNOTATIONS
      end

      context 'with position "before"' do
        let(:options) { AnnotateRb::Options.new({position_in_class: "before"}) }

        let(:expected_content) do
          <<~CONTENT
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
          CONTENT
        end

        it "adds annotations to empty file" do
          is_expected.to eq(expected_content)
        end
      end

      context 'with position "after"' do
        let(:options) { AnnotateRb::Options.new({position_in_class: "after"}) }

        let(:expected_content) do
          <<~CONTENT
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
          CONTENT
        end

        it "adds annotations to empty file" do
          is_expected.to eq(expected_content)
        end
      end

      context 'with position "top"' do
        let(:options) { AnnotateRb::Options.new({position_in_class: "top"}) }

        let(:expected_content) do
          <<~CONTENT
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
          CONTENT
        end

        it "adds annotations to empty file" do
          is_expected.to eq(expected_content)
        end
      end

      context 'with position "bottom"' do
        let(:options) { AnnotateRb::Options.new({position_in_class: "bottom"}) }

        let(:expected_content) do
          <<~CONTENT
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
          CONTENT
        end

        it "adds annotations to empty file" do
          is_expected.to eq(expected_content)
        end
      end
    end

    context "when file contains only whitespace and comments" do
      let(:file_content) do
        <<~FILE
          # Some random comment
          
          # Another comment
        FILE
      end
      let(:new_annotations) do
        <<~ANNOTATIONS
          # == Schema Information
          #
          # Table name: users
          #
          #  id                     :bigint           not null, primary key
          #
        ANNOTATIONS
      end

      context 'with position "before"' do
        let(:options) { AnnotateRb::Options.new({position_in_class: "before"}) }

        let(:expected_content) do
          <<~CONTENT
            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
            # Some random comment
            
            # Another comment
          CONTENT
        end

        it "adds annotations at the beginning of file with only comments" do
          is_expected.to eq(expected_content)
        end
      end

      context 'with position "after"' do
        let(:options) { AnnotateRb::Options.new({position_in_class: "after"}) }

        let(:expected_content) do
          <<~CONTENT
            # Some random comment
            
            # Another comment

            # == Schema Information
            #
            # Table name: users
            #
            #  id                     :bigint           not null, primary key
            #
          CONTENT
        end

        it "adds annotations at the end of file with only comments" do
          is_expected.to eq(expected_content)
        end
      end
    end

    context "with an erb fixture file" do
      let(:annotation_position) { :position_in_fixture }
      let(:parser_klass) { AnnotateRb::ModelAnnotator::FileToParserMapper.map("users.yml") }
      let(:new_annotations) do
        <<~ANNOTATIONS
          # == Schema Information
          #
          # Table name: users
          #
          #  id   :integer          not null, primary key
          #  name :string
          #
        ANNOTATIONS
      end

      context "when the file starts with a multi-line erb block" do
        let(:options) { AnnotateRb::Options.new({position_in_fixture: "before_doc"}) }
        let(:file_content) do
          <<~FILE
            <%
              total = 2
            %>
            <% total.times do |i| %>
            user_<%= i %>:
              name: User <%= i %>
            <% end %>
          FILE
        end
        let(:expected_content) do
          <<~CONTENT
            # == Schema Information
            #
            # Table name: users
            #
            #  id   :integer          not null, primary key
            #  name :string
            #
            <%
              total = 2
            %>
            <% total.times do |i| %>
            user_<%= i %>:
              name: User <%= i %>
            <% end %>
          CONTENT
        end

        it "writes the annotation above the erb block, not inside it" do
          is_expected.to eq(expected_content)
        end
      end

      context "when the erb block is preceded by a comment" do
        let(:options) { AnnotateRb::Options.new({position_in_fixture: "before_doc"}) }
        let(:file_content) do
          <<~FILE
            # Read about fixtures at https://api.rubyonrails.org/classes/ActiveRecord/FixtureSet.html

            <% 1.upto(3) do |i| %>
            user_<%= i %>:
              name: User <%= i %>
            <% end %>
          FILE
        end
        let(:expected_content) do
          <<~CONTENT
            # Read about fixtures at https://api.rubyonrails.org/classes/ActiveRecord/FixtureSet.html

            # == Schema Information
            #
            # Table name: users
            #
            #  id   :integer          not null, primary key
            #  name :string
            #
            <% 1.upto(3) do |i| %>
            user_<%= i %>:
              name: User <%= i %>
            <% end %>
          CONTENT
        end

        it "writes the annotation above the erb block, not inside the loop" do
          is_expected.to eq(expected_content)
        end
      end
    end
  end
end
