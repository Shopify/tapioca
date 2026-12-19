# typed: strict
# frozen_string_literal: true

return unless defined?(RuboCop::AST::NodePattern::Macros)

module Tapioca
  module Dsl
    module Compilers
      # `Tapioca::Dsl::Compilers::RubocopNodePattern` generates RBI files for modules that define methods with the
      # [`def_node_matcher` and `def_node_search`](https://docs.rubocop.org/rubocop-ast/node_pattern.html) macros
      # of RuboCop, which is what most cops do.
      #
      # For example, with the following cop:
      #
      # ~~~rb
      # class NoPuts < RuboCop::Cop::Base
      #   def_node_matcher :puts_call?, "(send nil? :puts ...)"
      #   def_node_search :contains_puts?, "(send nil? :puts ...)"
      #
      #   def on_send(node)
      #     add_offense(node) if puts_call?(node)
      #   end
      # end
      # ~~~
      #
      # this compiler will produce the RBI file `no_puts.rbi` with the following content:
      #
      # ~~~rbi
      # # no_puts.rbi
      # # typed: true
      # class NoPuts
      #   sig { params(node: ::RuboCop::AST::Node, block: T.untyped).returns(T.nilable(TrueClass)) }
      #   def contains_puts?(node, &block); end
      #
      #   sig { params(node: T.nilable(::RuboCop::AST::Node), block: T.untyped).returns(T.untyped) }
      #   def puts_call?(node = T.unsafe(nil), &block); end
      # end
      # ~~~
      #
      # Positional (`%1`) and keyword (`%name`) parameters of a pattern become untyped parameters of the method.
      # For a pattern with keyword defaults, the `without_defaults_*` method that RuboCop defines is included too.
      #
      # Methods that are defined in gems are skipped, since the RBI files of those gems already declare them.
      #: [ConstantType = Module[top]]
      class RubocopNodePattern < Compiler
        WITHOUT_DEFAULTS_PREFIX = "without_defaults_"

        # @override
        #: -> void
        def decorate
          root.create_path(constant) do |scope|
            self.class.node_pattern_methods(constant).each do |method_def|
              name = method_def.name.to_s
              create_node_pattern_method(scope, name, method_def)
              next unless name.start_with?(WITHOUT_DEFAULTS_PREFIX)

              # Keyword defaults are filled in by a second method, which takes any arguments and passes them on.
              create_node_pattern_method(
                scope,
                name.delete_prefix(WITHOUT_DEFAULTS_PREFIX),
                method_def,
                optional_keywords: true,
              )
            end
          end
        end

        class << self
          include GemHelper

          # @override
          #: -> Enumerable[Module[top]]
          def gather_constants
            all_modules.select do |mod|
              ::RuboCop::AST::NodePattern::Macros === mod && node_pattern_methods(mod).any?
            end
          end

          # The macros name the first parameter of the methods they define `param0`,
          # with a default for `def_node_matcher` and without one for `def_node_search`.
          #: (Module[top] mod) -> Array[UnboundMethod]
          def node_pattern_methods(mod)
            method_names = mod.instance_methods(false) + mod.private_instance_methods(false)

            method_names.filter_map do |method_name|
              method_def = mod.instance_method(method_name)
              next unless method_def.parameters.dig(0, 1) == :param0

              path = method_def.source_location&.first
              next if path.nil? || gem_in_bundle_path?(path) || gem_in_ruby_path?(path)

              method_def
            end
          end
        end

        private

        #: (RBI::Scope scope, String name, UnboundMethod method_def, ?optional_keywords: bool) -> void
        def create_node_pattern_method(scope, name, method_def, optional_keywords: false)
          matcher = method_def.parameters.dig(0, 0) == :opt
          return_type = !matcher && name.end_with?("?") ? "T.nilable(TrueClass)" : "T.untyped"

          parameters = method_def.parameters.drop(1).map do |type, parameter_name|
            parameter_name = parameter_name.to_s

            if type == :req
              create_param(parameter_name, type: "T.untyped")
            elsif optional_keywords
              create_kw_opt_param(parameter_name, type: "T.untyped", default: "T.unsafe(nil)")
            else
              create_kw_param(parameter_name, type: "T.untyped")
            end
          end

          # A matcher can be called with `nil`, a search calls `each_node` on its argument.
          node = if matcher
            create_opt_param("node", type: "T.nilable(::RuboCop::AST::Node)", default: "T.unsafe(nil)")
          else
            create_param("node", type: "::RuboCop::AST::Node")
          end

          scope.create_method(
            name,
            parameters: [node, *parameters, create_block_param("block", type: "T.untyped")],
            return_type: return_type,
            visibility: visibility_of(name),
          )
        end

        #: (String name) -> RBI::Visibility
        def visibility_of(name)
          if constant.private_method_defined?(name)
            RBI::Private.new
          elsif constant.protected_method_defined?(name)
            RBI::Protected.new
          else
            RBI::Public.new
          end
        end
      end
    end
  end
end
