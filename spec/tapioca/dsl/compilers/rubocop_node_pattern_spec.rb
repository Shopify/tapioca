# typed: strict
# frozen_string_literal: true

require "spec_helper"

module Tapioca
  module Dsl
    module Compilers
      class RubocopNodePatternSpec < ::DslSpec
        include Tapioca::Helpers::Test::Isolation

        describe "Tapioca::Dsl::Compilers::RubocopNodePattern" do
          #: -> void
          def before_setup
            require "rubocop"
          end

          describe "initialize" do
            it "gathers no constants if the only node pattern methods are defined in gems" do
              assert_empty(gathered_constants)
            end

            it "gathers only modules that define node pattern methods" do
              add_ruby_file("content.rb", <<~RUBY)
                class NoPuts < RuboCop::Cop::Base
                  def_node_matcher :puts_call?, "(send nil? :puts ...)"
                end

                class NoPutsAtAll < NoPuts
                end

                class NoPatterns < RuboCop::Cop::Base
                  def on_send(node)
                  end
                end

                module PutsHelper
                  extend RuboCop::AST::NodePattern::Macros

                  def_node_search :contains_puts?, "(send nil? :puts ...)"
                end

                class User
                  def rename(param0)
                  end
                end
              RUBY

              assert_equal(["NoPuts", "PutsHelper"], gathered_constants)
            end
          end

          describe "decorate" do
            it "generates correct RBI file for a node matcher" do
              add_ruby_file("no_puts.rb", <<~RUBY)
                class NoPuts < RuboCop::Cop::Base
                  def_node_matcher :puts_call?, "(send nil? :puts ...)"
                  def_node_matcher :puts_argument, "(send nil? :puts $_)"

                  def on_send(node)
                    add_offense(node) if puts_call?(node)
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                class NoPuts
                  sig { params(node: T.nilable(::RuboCop::AST::Node), block: T.untyped).returns(T.untyped) }
                  def puts_argument(node = T.unsafe(nil), &block); end

                  sig { params(node: T.nilable(::RuboCop::AST::Node), block: T.untyped).returns(T.untyped) }
                  def puts_call?(node = T.unsafe(nil), &block); end
                end
              RBI

              assert_equal(expected, rbi_for(:NoPuts))
            end

            it "generates correct RBI file for a node search" do
              add_ruby_file("no_puts.rb", <<~RUBY)
                class NoPuts < RuboCop::Cop::Base
                  def_node_search :contains_puts?, "(send nil? :puts ...)"
                  def_node_search :puts_calls, "(send nil? :puts ...)"
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                class NoPuts
                  sig { params(node: ::RuboCop::AST::Node, block: T.untyped).returns(T.nilable(TrueClass)) }
                  def contains_puts?(node, &block); end

                  sig { params(node: ::RuboCop::AST::Node, block: T.untyped).returns(T.untyped) }
                  def puts_calls(node, &block); end
                end
              RBI

              assert_equal(expected, rbi_for(:NoPuts))
            end

            it "generates correct RBI file for patterns with parameters" do
              add_ruby_file("no_output.rb", <<~RUBY)
                class NoOutput < RuboCop::Cop::Base
                  def_node_matcher :output_call?, "(send nil? %1 %2 ...)"
                  def_node_matcher :output_call_to?, "(send %receiver %1 ...)"
                  def_node_search :contains_output?, "(send nil? %1 ...)"
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                class NoOutput
                  sig { params(node: ::RuboCop::AST::Node, param1: T.untyped, block: T.untyped).returns(T.nilable(TrueClass)) }
                  def contains_output?(node, param1, &block); end

                  sig { params(node: T.nilable(::RuboCop::AST::Node), param1: T.untyped, param2: T.untyped, block: T.untyped).returns(T.untyped) }
                  def output_call?(node = T.unsafe(nil), param1, param2, &block); end

                  sig { params(node: T.nilable(::RuboCop::AST::Node), param1: T.untyped, receiver: T.untyped, block: T.untyped).returns(T.untyped) }
                  def output_call_to?(node = T.unsafe(nil), param1, receiver:, &block); end
                end
              RBI

              assert_equal(expected, rbi_for(:NoOutput))
            end

            it "generates correct RBI file for patterns with keyword defaults" do
              add_ruby_file("no_output.rb", <<~RUBY)
                class NoOutput < RuboCop::Cop::Base
                  def_node_matcher :output_call?, "(send nil? %method_name ...)", method_name: :puts
                  def_node_search :contains_output?, "(send nil? %method_name ...)", method_name: :puts
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                class NoOutput
                  sig { params(node: ::RuboCop::AST::Node, method_name: T.untyped, block: T.untyped).returns(T.nilable(TrueClass)) }
                  def contains_output?(node, method_name: T.unsafe(nil), &block); end

                  sig { params(node: T.nilable(::RuboCop::AST::Node), method_name: T.untyped, block: T.untyped).returns(T.untyped) }
                  def output_call?(node = T.unsafe(nil), method_name: T.unsafe(nil), &block); end

                  sig { params(node: ::RuboCop::AST::Node, method_name: T.untyped, block: T.untyped).returns(T.nilable(TrueClass)) }
                  def without_defaults_contains_output?(node, method_name:, &block); end

                  sig { params(node: T.nilable(::RuboCop::AST::Node), method_name: T.untyped, block: T.untyped).returns(T.untyped) }
                  def without_defaults_output_call?(node = T.unsafe(nil), method_name:, &block); end
                end
              RBI

              assert_equal(expected, rbi_for(:NoOutput))
            end

            it "generates correct RBI file for non-public node pattern methods" do
              add_ruby_file("no_puts.rb", <<~RUBY)
                class NoPuts < RuboCop::Cop::Base
                  private def_node_matcher :puts_call?, "(send nil? :puts ...)"
                  protected def_node_search :contains_puts?, "(send nil? :puts ...)"
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                class NoPuts
                  protected

                  sig { params(node: ::RuboCop::AST::Node, block: T.untyped).returns(T.nilable(TrueClass)) }
                  def contains_puts?(node, &block); end

                  private

                  sig { params(node: T.nilable(::RuboCop::AST::Node), block: T.untyped).returns(T.untyped) }
                  def puts_call?(node = T.unsafe(nil), &block); end
                end
              RBI

              assert_equal(expected, rbi_for(:NoPuts))
            end

            it "generates correct RBI file for a module that extends the node pattern macros" do
              add_ruby_file("puts_helper.rb", <<~RUBY)
                module PutsHelper
                  extend RuboCop::AST::NodePattern::Macros

                  def_node_matcher :puts_call?, "(send nil? :puts ...)"
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module PutsHelper
                  sig { params(node: T.nilable(::RuboCop::AST::Node), block: T.untyped).returns(T.untyped) }
                  def puts_call?(node = T.unsafe(nil), &block); end
                end
              RBI

              assert_equal(expected, rbi_for(:PutsHelper))
            end

            it "does not generate inherited node pattern methods" do
              add_ruby_file("no_debugger.rb", <<~RUBY)
                class NoDebugger < RuboCop::Cop::Lint::Debugger
                  def_node_matcher :binding_call?, "(send nil? :binding)"
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                class NoDebugger
                  sig { params(node: T.nilable(::RuboCop::AST::Node), block: T.untyped).returns(T.untyped) }
                  def binding_call?(node = T.unsafe(nil), &block); end
                end
              RBI

              assert_equal(expected, rbi_for(:NoDebugger))
            end
          end
        end
      end
    end
  end
end
