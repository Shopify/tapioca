# typed: strict
# frozen_string_literal: true

require "spec_helper"

module Tapioca
  module Dsl
    module Compilers
      class ActiveRecordColumnsSpec < ::DslSpec
        extend Tapioca::Helpers::Test::Template

        describe "Tapioca::Dsl::Compilers::ActiveRecordColumns" do
          #: -> void
          def before_setup
            require "active_record"
          end

          describe "initialize" do
            it "gathers no constants if there are no ActiveRecord subclasses" do
              assert_empty(gathered_constants)
            end

            it "gathers only ActiveRecord subclasses" do
              add_ruby_file("content.rb", <<~RUBY)
                class Post < ActiveRecord::Base
                end

                class Current
                end
              RUBY

              assert_equal(["Post"], gathered_constants)
            end

            it "rejects abstract ActiveRecord subclasses" do
              add_ruby_file("content.rb", <<~RUBY)
                class Post < ActiveRecord::Base
                end

                class Current < ActiveRecord::Base
                  self.abstract_class = true
                end
              RUBY

              assert_equal(["Post"], gathered_constants)
            end
          end

          describe "decorate" do
            before do
              require "active_record"

              ::ActiveRecord::Base.establish_connection(
                adapter: "sqlite3",
                database: ":memory:",
              )
            end

            describe "by default" do
              it "generates default columns with persisted types and respects db nullability" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                expected = template(<<~RBI, trim_mode: "-")
                  # typed: strong

                  class Post
                    include GeneratedAttributeMethods

                    module GeneratedAttributeMethods
                      sig { returns(::Integer) }
                      def id; end

                      sig { params(value: ::Integer).returns(::Integer) }
                      def id=(value); end

                      sig { returns(T::Boolean) }
                      def id?; end

                      sig { returns(T.nilable(::Integer)) }
                      def id_before_last_save; end

                      sig { returns(T.untyped) }
                      def id_before_type_cast; end

                      sig { returns(T::Boolean) }
                      def id_came_from_user?; end

                      sig { returns(T.nilable([::Integer, ::Integer])) }
                      def id_change; end

                      sig { returns(T.nilable([::Integer, ::Integer])) }
                      def id_change_to_be_saved; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable(::Integer)) }
                      def id_in_database; end

                      sig { returns(T.nilable([::Integer, ::Integer])) }
                      def id_previous_change; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_previously_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable(::Integer)) }
                      def id_previously_was; end

                      sig { returns(::Integer) }
                      def id_value; end

                      sig { params(value: ::Integer).returns(::Integer) }
                      def id_value=(value); end

                      sig { returns(T::Boolean) }
                      def id_value?; end

                      sig { returns(T.nilable(::Integer)) }
                      def id_value_before_last_save; end

                      sig { returns(T.untyped) }
                      def id_value_before_type_cast; end

                      sig { returns(T::Boolean) }
                      def id_value_came_from_user?; end

                      sig { returns(T.nilable([::Integer, ::Integer])) }
                      def id_value_change; end

                      sig { returns(T.nilable([::Integer, ::Integer])) }
                      def id_value_change_to_be_saved; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_value_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable(::Integer)) }
                      def id_value_in_database; end

                      sig { returns(T.nilable([::Integer, ::Integer])) }
                      def id_value_previous_change; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_value_previously_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable(::Integer)) }
                      def id_value_previously_was; end

                      sig { returns(T.nilable(::Integer)) }
                      def id_value_was; end

                      sig { void }
                      def id_value_will_change!; end

                      sig { returns(T.nilable(::Integer)) }
                      def id_was; end

                      sig { void }
                      def id_will_change!; end

                      sig { void }
                      def restore_id!; end

                      sig { void }
                      def restore_id_value!; end

                      sig { returns(T.nilable([::Integer, ::Integer])) }
                      def saved_change_to_id; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def saved_change_to_id?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable([::Integer, ::Integer])) }
                      def saved_change_to_id_value; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def saved_change_to_id_value?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def will_save_change_to_id?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def will_save_change_to_id_value?(from: T.unsafe(nil), to: T.unsafe(nil)); end
                    end
                  end
                RBI

                assert_equal(expected, rbi_for(:Post))
              end

              it "generates attributes with persisted types and respects db nullability" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.string :body
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                expected = indented(<<~RBI, 2)
                  module GeneratedAttributeMethods
                    sig { returns(T.nilable(::String)) }
                    def body; end

                    sig { params(value: T.nilable(::String)).returns(T.nilable(::String)) }
                    def body=(value); end

                    sig { returns(T::Boolean) }
                    def body?; end
                RBI

                assert_includes(rbi_for(:Post), expected)
              end

              it "handles composite primary keys" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts, primary_key: [:a, :b] do |t|
                        t.string :a, null: false
                        t.integer :b, null: false
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                expected = indented(<<~RBI, 4)
                  sig { returns([::String, ::Integer]) }
                  def id; end
                RBI

                assert_includes(rbi_for(:Post), expected)
              end

              it "uses ActiveModel::Type::Value types when inheriting from EncryptedAttributeType" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.string :custom
                      end
                    end
                  end
                RUBY

                add_ruby_file("custom_type.rb", <<~RUBY)
                  class CustomType < ActiveRecord::Encryption::EncryptedAttributeType
                    extend T::Sig

                    sig { params(value: T.untyped).returns(T.nilable(CustomType)) }
                    def deserialize(value)
                      CustomType.new(value) unless value.nil?
                    end

                    def serialize(value)
                      value
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                    attribute :custom, CustomType.new(
                      scheme: ActiveRecord::Encryption::Scheme.new,
                    )
                  end
                RUBY

                expected = indented(<<~RBI, 2)
                  module GeneratedAttributeMethods
                    sig { returns(T.nilable(::CustomType)) }
                    def custom; end
                RBI

                assert_includes(rbi_for(:Post), expected)
              end

              it "strips T.nilable from sigs in persisted mode when using EncryptedAttributeType" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.string :custom, null: false
                      end
                    end
                  end
                RUBY

                add_ruby_file("custom_type.rb", <<~RUBY)
                  class CustomType < ActiveRecord::Encryption::EncryptedAttributeType
                    extend T::Sig

                    sig { params(value: T.untyped).returns(T.nilable(CustomType)) }
                    def deserialize(value)
                      CustomType.new(value) unless value.nil?
                    end

                    def serialize(value)
                      value
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                    attribute :custom, CustomType.new(
                      scheme: ActiveRecord::Encryption::Scheme.new,
                    )
                  end
                RUBY

                expected = indented(<<~RBI, 2)
                  module GeneratedAttributeMethods
                    sig { returns(::CustomType) }
                    def custom; end
                RBI

                assert_includes(rbi_for(:Post), expected)
              end

              it "respects nullability of attributes" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.string :title, null: false
                        t.string :body, null: true
                        t.timestamps
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                output = rbi_for(:Post)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable(::String)) }
                  def body; end

                  sig { params(value: T.nilable(::String)).returns(T.nilable(::String)) }
                  def body=(value); end

                  sig { returns(T::Boolean) }
                  def body?; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(::String) }
                  def title; end

                  sig { params(value: ::String).returns(::String) }
                  def title=(value); end

                  sig { returns(T::Boolean) }
                  def title?; end
                RBI
                assert_includes(output, expected)
              end

              it "skips columns with names that can't be Ruby method names" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.string :"4_to_5"
                        t.string :"foo-bar"
                        t.string :"@foo"
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                output = rbi_for(:Post)

                # "4_to_5" should never be the start of a method name,
                # but method names like "saved_change_to_4_to_5" are fine.
                refute_includes(output, "def 4_to_5")
                # no method name should include "foo-bar"
                refute_includes(output, "foo-bar")
                # no method name should include "@foo"
                refute_includes(output, "@foo")
              end

              it "generates a proper type for every ActiveRecord column type" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.integer :integer_column
                        t.string :string_column
                        t.date :date_column
                        t.decimal :decimal_column
                        t.float :float_column
                        t.boolean :boolean_column
                        t.datetime :datetime_column
                        t.decimal :money_column
                        t.text :serialized_column
                        # Ideally this would also test t.enum but that is not supported by sqlite
                        t.integer :integer_enum_column
                        t.string :string_enum_column
                        t.binary :binary_column
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  require "rails/railtie"
                  require "money"

                  class Post < ActiveRecord::Base
                    money_column(:money_column, currency: "USD")
                    serialize :serialized_column
                    enum :integer_enum_column, [ :active, :archived ]
                    enum :string_enum_column, { high: 'high', low: 'low' }
                  end
                RUBY

                output = rbi_for(:Post)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(::Integer)).returns(T.nilable(::Integer)) }
                  def integer_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(::String)).returns(T.nilable(::String)) }
                  def string_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(::Date)).returns(T.nilable(::Date)) }
                  def date_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(::BigDecimal)).returns(T.nilable(::BigDecimal)) }
                  def decimal_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(::Float)).returns(T.nilable(::Float)) }
                  def float_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(T::Boolean)).returns(T.nilable(T::Boolean)) }
                  def boolean_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(::Time)).returns(T.nilable(::Time)) }
                  def datetime_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(::Money)).returns(T.nilable(::Money)) }
                  def money_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.untyped).returns(T.untyped) }
                  def serialized_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable(::String)) }
                  def integer_enum_column; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(T.any(::String, ::Symbol, ::Integer))).returns(T.nilable(T.any(::String, ::Symbol, ::Integer))) }
                  def integer_enum_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable(::String)) }
                  def string_enum_column; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(T.any(::String, ::Symbol))).returns(T.nilable(T.any(::String, ::Symbol))) }
                  def string_enum_column=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable(::String)) }
                  def binary_column; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(::String)).returns(T.nilable(::String)) }
                  def binary_column=(value); end
                RBI
                assert_includes(output, expected)
              end

              it "generates correct types for serialized columns" do
                add_ruby_file("schema.rb", <<~RUBY)
                  class CustomCoder
                    def self.dump(value); nil end
                    def self.load; nil end
                  end

                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.text :serialized_column_array
                        t.text :serialized_column_custom
                        t.text :serialized_column_hash
                        t.text :serialized_column_json
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                    serialize :serialized_column_array, type: Array
                    serialize :serialized_column_hash, type: Hash
                    serialize :serialized_column_json, coder: JSON
                    serialize :serialized_column_custom, coder: CustomCoder
                  end
                RUBY

                output = rbi_for(:Post)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(T::Array[T.untyped])).returns(T.nilable(T::Array[T.untyped])) }
                  def serialized_column_array=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T::Array[T.untyped]) }
                  def serialized_column_array; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.untyped).returns(T.untyped) }
                  def serialized_column_custom=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.untyped) }
                  def serialized_column_custom; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(T::Hash[T.untyped, T.untyped])).returns(T.nilable(T::Hash[T.untyped, T.untyped])) }
                  def serialized_column_hash=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T::Hash[T.untyped, T.untyped]) }
                  def serialized_column_hash; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.untyped).returns(T.untyped) }
                  def serialized_column_json=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.untyped) }
                  def serialized_column_json; end
                RBI
                assert_includes(output, expected)
              end

              it "falls back to generating BigDecimal for money column if MoneyColumn is not defined" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.decimal :money_column
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  require "rails/railtie"
                  require "money"

                  class Post < ActiveRecord::Base
                    money_column(:money_column, currency: "USD")
                  end

                  # Make `MoneyColumn` disappear artificially
                  Object.send(:remove_const, :MoneyColumn)
                RUBY

                output = rbi_for(:Post)

                expected = indented(<<~RBI, 4)
                  sig { params(value: T.nilable(::BigDecimal)).returns(T.nilable(::BigDecimal)) }
                  def money_column=(value); end
                RBI
                assert_includes(output, expected)
              end

              it "generates proper types for time_zone_aware_attributes" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Base.time_zone_aware_attributes = true
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.timestamp :timestamp_column
                        t.datetime :datetime_column
                        t.time :time_column
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                output = rbi_for(:Post)

                setter_type = "T.nilable(T.any(::Time, ::ActiveSupport::TimeWithZone))"
                %w[timestamp_column datetime_column time_column].each do |column|
                  expected = indented(<<~RBI, 4)
                    sig { returns(T.nilable(::ActiveSupport::TimeWithZone)) }
                    def #{column}; end

                    sig { params(value: #{setter_type}).returns(#{setter_type}) }
                    def #{column}=(value); end
                  RBI
                  assert_includes(output, expected)
                end
              end

              it "preserves timezone-aware PostgreSQL range signatures" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  require "active_record/connection_adapters/postgresql/oid/range"

                  class Post < ActiveRecord::Base
                    self.time_zone_aware_attributes = true
                    self.time_zone_aware_types += [:tsrange, :tstzrange]

                    range_type = ActiveRecord::ConnectionAdapters::PostgreSQL::OID::Range
                    datetime_type = ActiveRecord::Type::DateTime.new
                    attribute :tsrange_column, range_type.new(datetime_type, :tsrange)
                    attribute :tstzrange_column, range_type.new(datetime_type, :tstzrange)
                    normalizes :tstzrange_column, with: ->(value) { value }
                  end
                RUBY

                output = rbi_for(:Post)
                %w[tsrange_column tstzrange_column].each do |column|
                  expected = indented(<<~RBI, 4)
                    sig { returns(::ActiveSupport::TimeWithZone) }
                    def #{column}; end

                    sig { params(value: ::ActiveSupport::TimeWithZone).returns(::ActiveSupport::TimeWithZone) }
                    def #{column}=(value); end
                  RBI
                  assert_includes(output, expected)
                end
              end

              it "generates methods for alias_attributes" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.string :name
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                    alias_attribute :author, :name
                  end
                RUBY

                output = rbi_for(:Post)

                expected = indented(<<~RBI, 2)
                  module GeneratedAttributeMethods
                    sig { returns(T.nilable(::String)) }
                    def author; end

                    sig { params(value: T.nilable(::String)).returns(T.nilable(::String)) }
                    def author=(value); end

                    sig { returns(T::Boolean) }
                    def author?; end

                    sig { returns(T.nilable(::String)) }
                    def author_before_last_save; end

                    sig { returns(T.untyped) }
                    def author_before_type_cast; end

                    sig { returns(T::Boolean) }
                    def author_came_from_user?; end

                    sig { returns(T.nilable([T.nilable(::String), T.nilable(::String)])) }
                    def author_change; end

                    sig { returns(T.nilable([T.nilable(::String), T.nilable(::String)])) }
                    def author_change_to_be_saved; end

                    sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                    def author_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                    sig { returns(T.nilable(::String)) }
                    def author_in_database; end

                    sig { returns(T.nilable([T.nilable(::String), T.nilable(::String)])) }
                    def author_previous_change; end

                    sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                    def author_previously_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                    sig { returns(T.nilable(::String)) }
                    def author_previously_was; end

                    sig { returns(T.nilable(::String)) }
                    def author_was; end

                    sig { void }
                    def author_will_change!; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { void }
                  def restore_author!; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable([T.nilable(::String), T.nilable(::String)])) }
                  def saved_change_to_author; end

                  sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                  def saved_change_to_author?(from: T.unsafe(nil), to: T.unsafe(nil)); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                  def will_save_change_to_author?(from: T.unsafe(nil), to: T.unsafe(nil)); end
                RBI
                assert_includes(output, expected)
              end

              it "ignores conflicting alias_attributes" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.string :body
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                    alias_attribute :body?, :body
                  end
                RUBY

                output = rbi_for(:Post)

                expected = indented(<<~RBI, 2)
                  module GeneratedAttributeMethods
                    sig { returns(T.nilable(::String)) }
                    def body; end

                    sig { params(value: T.nilable(::String)).returns(T.nilable(::String)) }
                    def body=(value); end

                    sig { returns(T::Boolean) }
                    def body?; end

                    sig { returns(T.nilable(::String)) }
                    def body_before_last_save; end

                    sig { returns(T.untyped) }
                    def body_before_type_cast; end

                    sig { returns(T::Boolean) }
                    def body_came_from_user?; end

                    sig { returns(T.nilable([T.nilable(::String), T.nilable(::String)])) }
                    def body_change; end

                    sig { returns(T.nilable([T.nilable(::String), T.nilable(::String)])) }
                    def body_change_to_be_saved; end

                    sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                    def body_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                    sig { returns(T.nilable(::String)) }
                    def body_in_database; end

                    sig { returns(T.nilable([T.nilable(::String), T.nilable(::String)])) }
                    def body_previous_change; end

                    sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                    def body_previously_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                    sig { returns(T.nilable(::String)) }
                    def body_previously_was; end

                    sig { returns(T.nilable(::String)) }
                    def body_was; end

                    sig { void }
                    def body_will_change!; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { void }
                  def restore_body!; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable([T.nilable(::String), T.nilable(::String)])) }
                  def saved_change_to_body; end

                  sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                  def saved_change_to_body?(from: T.unsafe(nil), to: T.unsafe(nil)); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                  def will_save_change_to_body?(from: T.unsafe(nil), to: T.unsafe(nil)); end
                RBI
                assert_includes(output, expected)
              end

              it "generates methods for virtual attributes" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                    attribute :publication_date, :date
                  end
                RUBY

                output = rbi_for(:Post)

                expected = indented(<<~RBI, 4)
                  sig { returns(::Date) }
                  def publication_date; end

                  sig { params(value: ::Date).returns(::Date) }
                  def publication_date=(value); end

                  sig { returns(T::Boolean) }
                  def publication_date?; end

                  sig { returns(T.nilable(::Date)) }
                  def publication_date_before_last_save; end

                  sig { returns(T.untyped) }
                  def publication_date_before_type_cast; end

                  sig { returns(T::Boolean) }
                  def publication_date_came_from_user?; end

                  sig { returns(T.nilable([::Date, ::Date])) }
                  def publication_date_change; end

                  sig { returns(T.nilable([::Date, ::Date])) }
                  def publication_date_change_to_be_saved; end

                  sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                  def publication_date_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                  sig { returns(T.nilable(::Date)) }
                  def publication_date_in_database; end

                  sig { returns(T.nilable([::Date, ::Date])) }
                  def publication_date_previous_change; end

                  sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                  def publication_date_previously_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                  sig { returns(T.nilable(::Date)) }
                  def publication_date_previously_was; end

                  sig { returns(T.nilable(::Date)) }
                  def publication_date_was; end

                  sig { void }
                  def publication_date_will_change!; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { void }
                  def restore_publication_date!; end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable([::Date, ::Date])) }
                  def saved_change_to_publication_date; end

                  sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                  def saved_change_to_publication_date?(from: T.unsafe(nil), to: T.unsafe(nil)); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                  def will_save_change_to_publication_date?(from: T.unsafe(nil), to: T.unsafe(nil)); end
                RBI
                assert_includes(output, expected)
              end

              it "discovers cast type for normalized attributes" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Base.time_zone_aware_attributes = true
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.string :title
                        t.datetime :published_at
                        t.integer :recorded_at
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                    class ZonedEpochType < ActiveRecord::Type::Value
                      extend(T::Sig)

                      sig { params(value: T.nilable(Integer)).returns(T.nilable(::ActiveSupport::TimeWithZone)) }
                      def deserialize(value)
                        ActiveSupport::TimeZone["UTC"].at(value) unless value.nil?
                      end
                    end

                    attribute :recorded_at, ZonedEpochType.new

                    normalizes :title, with: ->(title) { title.titleize }
                    normalizes :published_at, with: ->(value) { value }
                    normalizes :recorded_at, with: ->(value) { value }
                  end
                RUBY

                output = rbi_for(:Post)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable(::String)) }
                  def title; end

                  sig { params(value: T.nilable(::String)).returns(T.nilable(::String)) }
                  def title=(value); end

                  sig { returns(T::Boolean) }
                  def title?; end
                RBI

                assert_includes(output, expected)

                setter_type = "T.nilable(T.any(::Time, ::ActiveSupport::TimeWithZone))"
                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable(::ActiveSupport::TimeWithZone)) }
                  def published_at; end

                  sig { params(value: #{setter_type}).returns(#{setter_type}) }
                  def published_at=(value); end
                RBI
                assert_includes(output, expected)

                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable(::ActiveSupport::TimeWithZone)) }
                  def recorded_at; end

                  sig { params(value: T.nilable(::ActiveSupport::TimeWithZone)).returns(T.nilable(::ActiveSupport::TimeWithZone)) }
                  def recorded_at=(value); end
                RBI
                assert_includes(output, expected)
              end

              it "discovers custom type from signature on deserialize method" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.decimal :cost
                      end
                    end
                  end
                RUBY

                add_ruby_file("custom_type.rb", <<~RUBY)
                  class CustomType
                    attr_accessor :value

                    def initialize(number = 0.0)
                      @value = number
                    end

                    class Type < ActiveRecord::Type::Value
                      extend(T::Sig)

                      sig { params(value: Numeric).returns(::CustomType)}
                      def deserialize(value)
                        CustomType.new(value)
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                    attribute :cost, CustomType::Type.new
                  end
                RUBY

                expected = indented(<<~RBI, 4)
                  sig { returns(T.nilable(::CustomType)) }
                  def cost; end

                  sig { params(value: T.nilable(::CustomType)).returns(T.nilable(::CustomType)) }
                  def cost=(value); end
                RBI

                assert_includes(rbi_for(:Post), expected)
              end

              it "strips T.nilable from reflected signatures method for non-nilable columns in persisted mode" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.decimal :cost, null: false
                      end
                    end
                  end
                RUBY

                add_ruby_file("custom_type.rb", <<~RUBY)
                  class CustomType
                    attr_accessor :value

                    def initialize(number = 0.0)
                      @value = number
                    end

                    class Type < ActiveRecord::Type::Value
                      extend(T::Sig)

                      sig { params(value: T.nilable(Numeric)).returns(T.nilable(::CustomType))}
                      def deserialize(value)
                        CustomType.new(value) if value
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                    attribute :cost, CustomType::Type.new
                  end
                RUBY

                expected = indented(<<~RBI, 4)
                  sig { returns(::CustomType) }
                  def cost; end

                  sig { params(value: ::CustomType).returns(::CustomType) }
                  def cost=(value); end
                RBI

                assert_includes(rbi_for(:Post), expected)
              end

              it "generates id accessors when primary key isn't id" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts, primary_key: :number do |t|
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                    self.primary_key = :number
                  end
                RUBY

                expected = indented(<<~RBI, 4)
                  sig { returns(::Integer) }
                  def id; end
                RBI

                assert_includes(rbi_for(:Post), expected)
              end
            end

            describe "when compiled with 'untyped' column types" do
              it "generates attributes with untyped" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        t.string :body
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                expected = indented(<<~RBI, 2)
                  module GeneratedAttributeMethods
                    sig { returns(T.untyped) }
                    def body; end

                    sig { params(value: T.untyped).returns(T.untyped) }
                    def body=(value); end

                    sig { returns(T::Boolean) }
                    def body?; end
                RBI

                assert_includes(rbi_for(:Post, compiler_options: { ActiveRecordColumnTypes: "untyped" }), expected)
              end

              it "generates default columns with untyped" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                expected = template(<<~RBI, trim_mode: "-")
                  # typed: strong

                  class Post
                    include GeneratedAttributeMethods

                    module GeneratedAttributeMethods
                      sig { returns(T.untyped) }
                      def id; end

                      sig { params(value: T.untyped).returns(T.untyped) }
                      def id=(value); end

                      sig { returns(T::Boolean) }
                      def id?; end

                      sig { returns(T.untyped) }
                      def id_before_last_save; end

                      sig { returns(T.untyped) }
                      def id_before_type_cast; end

                      sig { returns(T::Boolean) }
                      def id_came_from_user?; end

                      sig { returns(T.nilable([T.untyped, T.untyped])) }
                      def id_change; end

                      sig { returns(T.nilable([T.untyped, T.untyped])) }
                      def id_change_to_be_saved; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.untyped) }
                      def id_in_database; end

                      sig { returns(T.nilable([T.untyped, T.untyped])) }
                      def id_previous_change; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_previously_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.untyped) }
                      def id_previously_was; end

                      sig { returns(T.untyped) }
                      def id_value; end

                      sig { params(value: T.untyped).returns(T.untyped) }
                      def id_value=(value); end

                      sig { returns(T::Boolean) }
                      def id_value?; end

                      sig { returns(T.untyped) }
                      def id_value_before_last_save; end

                      sig { returns(T.untyped) }
                      def id_value_before_type_cast; end

                      sig { returns(T::Boolean) }
                      def id_value_came_from_user?; end

                      sig { returns(T.nilable([T.untyped, T.untyped])) }
                      def id_value_change; end

                      sig { returns(T.nilable([T.untyped, T.untyped])) }
                      def id_value_change_to_be_saved; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_value_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.untyped) }
                      def id_value_in_database; end

                      sig { returns(T.nilable([T.untyped, T.untyped])) }
                      def id_value_previous_change; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_value_previously_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.untyped) }
                      def id_value_previously_was; end

                      sig { returns(T.untyped) }
                      def id_value_was; end

                      sig { void }
                      def id_value_will_change!; end

                      sig { returns(T.untyped) }
                      def id_was; end

                      sig { void }
                      def id_will_change!; end

                      sig { void }
                      def restore_id!; end

                      sig { void }
                      def restore_id_value!; end

                      sig { returns(T.nilable([T.untyped, T.untyped])) }
                      def saved_change_to_id; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def saved_change_to_id?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable([T.untyped, T.untyped])) }
                      def saved_change_to_id_value; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def saved_change_to_id_value?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def will_save_change_to_id?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def will_save_change_to_id_value?(from: T.unsafe(nil), to: T.unsafe(nil)); end
                    end
                  end
                RBI

                assert_equal(expected, rbi_for(:Post, compiler_options: { ActiveRecordColumnTypes: "untyped" }))
              end
            end

            describe "when compiled with 'nilable' column types" do
              it "generates attributes with nilable" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        # explicitly setting null to false to test that we always generate
                        # nilable column types despite this setting
                        t.string :body, null: false
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                expected = indented(<<~RBI, 2)
                  module GeneratedAttributeMethods
                    sig { returns(T.nilable(::String)) }
                    def body; end

                    sig { params(value: T.nilable(::String)).returns(T.nilable(::String)) }
                    def body=(value); end

                    sig { returns(T::Boolean) }
                    def body?; end
                RBI

                assert_includes(rbi_for(:Post, compiler_options: { ActiveRecordColumnTypes: "nilable" }), expected)
              end

              it "generates default columns with nilable" do
                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                expected = template(<<~RBI, trim_mode: "-")
                  # typed: strong

                  class Post
                    include GeneratedAttributeMethods

                    module GeneratedAttributeMethods
                      sig { returns(T.nilable(::Integer)) }
                      def id; end

                      sig { params(value: T.nilable(::Integer)).returns(T.nilable(::Integer)) }
                      def id=(value); end

                      sig { returns(T::Boolean) }
                      def id?; end

                      sig { returns(T.nilable(::Integer)) }
                      def id_before_last_save; end

                      sig { returns(T.untyped) }
                      def id_before_type_cast; end

                      sig { returns(T::Boolean) }
                      def id_came_from_user?; end

                      sig { returns(T.nilable([T.nilable(::Integer), T.nilable(::Integer)])) }
                      def id_change; end

                      sig { returns(T.nilable([T.nilable(::Integer), T.nilable(::Integer)])) }
                      def id_change_to_be_saved; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable(::Integer)) }
                      def id_in_database; end

                      sig { returns(T.nilable([T.nilable(::Integer), T.nilable(::Integer)])) }
                      def id_previous_change; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_previously_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable(::Integer)) }
                      def id_previously_was; end

                      sig { returns(T.nilable(::Integer)) }
                      def id_value; end

                      sig { params(value: T.nilable(::Integer)).returns(T.nilable(::Integer)) }
                      def id_value=(value); end

                      sig { returns(T::Boolean) }
                      def id_value?; end

                      sig { returns(T.nilable(::Integer)) }
                      def id_value_before_last_save; end

                      sig { returns(T.untyped) }
                      def id_value_before_type_cast; end

                      sig { returns(T::Boolean) }
                      def id_value_came_from_user?; end

                      sig { returns(T.nilable([T.nilable(::Integer), T.nilable(::Integer)])) }
                      def id_value_change; end

                      sig { returns(T.nilable([T.nilable(::Integer), T.nilable(::Integer)])) }
                      def id_value_change_to_be_saved; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_value_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable(::Integer)) }
                      def id_value_in_database; end

                      sig { returns(T.nilable([T.nilable(::Integer), T.nilable(::Integer)])) }
                      def id_value_previous_change; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def id_value_previously_changed?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable(::Integer)) }
                      def id_value_previously_was; end

                      sig { returns(T.nilable(::Integer)) }
                      def id_value_was; end

                      sig { void }
                      def id_value_will_change!; end

                      sig { returns(T.nilable(::Integer)) }
                      def id_was; end

                      sig { void }
                      def id_will_change!; end

                      sig { void }
                      def restore_id!; end

                      sig { void }
                      def restore_id_value!; end

                      sig { returns(T.nilable([T.nilable(::Integer), T.nilable(::Integer)])) }
                      def saved_change_to_id; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def saved_change_to_id?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { returns(T.nilable([T.nilable(::Integer), T.nilable(::Integer)])) }
                      def saved_change_to_id_value; end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def saved_change_to_id_value?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def will_save_change_to_id?(from: T.unsafe(nil), to: T.unsafe(nil)); end

                      sig { params(from: T.untyped, to: T.untyped).returns(T::Boolean) }
                      def will_save_change_to_id_value?(from: T.unsafe(nil), to: T.unsafe(nil)); end
                    end
                  end
                RBI

                assert_equal(expected, rbi_for(:Post, compiler_options: { ActiveRecordColumnTypes: "nilable" }))
              end
            end

            describe "when compiled with invalid column types" do
              it "shows an error but generates columns with 'persisted' column types" do
                expect_dsl_compiler_errors!

                add_ruby_file("schema.rb", <<~RUBY)
                  ActiveRecord::Migration.suppress_messages do
                    ActiveRecord::Schema.define do
                      create_table :posts do |t|
                        # explicitly setting null to false to test that we always generate
                        # nilable column types despite this setting
                        t.string :body, null: false
                      end
                    end
                  end
                RUBY

                add_ruby_file("post.rb", <<~RUBY)
                  class Post < ActiveRecord::Base
                  end
                RUBY

                expected = indented(<<~RBI, 2)
                  module GeneratedAttributeMethods
                    sig { returns(::String) }
                    def body; end

                    sig { params(value: ::String).returns(::String) }
                    def body=(value); end

                    sig { returns(T::Boolean) }
                    def body?; end
                RBI

                assert_includes(
                  rbi_for(:Post, compiler_options: { ActiveRecordColumnTypes: "non_existent_wrong_option_value" }),
                  expected,
                )

                assert_equal(1, generated_errors.size)
                assert_equal(<<~MSG.strip, generated_errors.first)
                  Unknown value for compiler option `ActiveRecordColumnTypes` given: `non_existent_wrong_option_value`.
                  Proceeding with the default value: `persisted`.
                MSG
              end
            end
          end
        end
      end
    end
  end
end
