# typed: strict
# frozen_string_literal: true

module Tapioca
  module Gem
    module Listeners
      class SorbetTypeVariables < Base
        include Runtime::Reflection

        private

        # @override
        #: (ScopeNodeAdded event) -> void
        def on_scope(event)
          constant = event.constant
          node = event.node

          compile_type_variable_declarations(node, constant)

          sclass = RBI::SingletonClass.new
          compile_type_variable_declarations(sclass, singleton_class_of(constant))
          node << sclass if sclass.nodes.length > 1
        end

        #: (RBI::Tree tree, Module[top] constant) -> void
        def compile_type_variable_declarations(tree, constant)
          type_variables = type_variables_for(constant)
          return if type_variables.empty? && !struct_subclass?(constant)

          # Map each type variable to its string representation.
          #
          # Each entry of `type_variables` maps a Module to a String, or
          # is a `has_attached_class!` declaration, and the order they are inserted
          # into the hash is the order they should be defined in the source code.
          type_variable_declarations = type_variables.filter_map do |type_variable|
            node = node_from_type_variable(type_variable)
            next unless node

            tree << node
          end

          # `Struct` declares `Elem` only in Sorbet's core RBI, so it never
          # reaches the registry at runtime. Sorbet still requires subclasses
          # to redeclare it, so emit it here unless already declared above.
          if struct_subclass?(constant) &&
              type_variable_declarations.none? { |node| node.is_a?(RBI::TypeMember) && node.name == "Elem" }
            tree << RBI::TypeMember.new("Elem", "type_member")
            type_variable_declarations << tree.nodes.last
          end

          return if type_variable_declarations.empty?

          tree << RBI::Extend.new("T::Generic")
        end

        # Sorbet requires type members to be redeclared in subclasses, so
        # merge in the ones registered on superclasses. A declaration closer
        # to `constant` wins over an inherited one with the same name.
        #: (Module[top] constant) -> Array[Tapioca::TypeVariableModule]
        def type_variables_for(constant)
          chain = [constant]
          if constant.is_a?(Class)
            superclass = constant.superclass
            while superclass
              chain << superclass
              superclass = superclass.superclass
            end
          end

          merged = {} #: Hash[String?, Tapioca::TypeVariableModule]
          chain.reverse_each do |ancestor|
            type_variables = Runtime::GenericTypeRegistry.lookup_type_variables(ancestor)
            next unless type_variables

            type_variables.each do |type_variable|
              if ancestor.equal?(constant)
                merged[type_variable.name] = type_variable
              elsif type_variable.type == Tapioca::TypeVariableModule::Type::Member
                merged[type_variable.name] = type_variable
              end
            end
          end

          merged.values
        end

        #: (Module[top] constant) -> bool
        def struct_subclass?(constant)
          return false unless constant.is_a?(Class)
          return false if constant.equal?(Struct)

          superclass = constant.superclass
          while superclass
            return true if superclass.equal?(Struct)

            superclass = superclass.superclass
          end

          false
        end

        #: (Tapioca::TypeVariableModule type_variable) -> RBI::Node?
        def node_from_type_variable(type_variable)
          case type_variable.type
          when Tapioca::TypeVariableModule::Type::HasAttachedClass
            RBI::Send.new(type_variable.serialize)
          else
            type_variable_name = type_variable.name
            return unless type_variable_name

            RBI::TypeMember.new(type_variable_name, type_variable.serialize)
          end
        end

        # @override
        #: (NodeAdded event) -> bool
        def ignore?(event)
          event.is_a?(Tapioca::Gem::ForeignScopeNodeAdded)
        end
      end
    end
  end
end
