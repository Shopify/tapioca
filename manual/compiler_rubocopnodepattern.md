## RubocopNodePattern

`Tapioca::Dsl::Compilers::RubocopNodePattern` generates RBI files for modules that define methods with the
[`def_node_matcher` and `def_node_search`](https://docs.rubocop.org/rubocop-ast/node_pattern.html) macros
of RuboCop, which is what most cops do.

For example, with the following cop:

~~~rb
class NoPuts < RuboCop::Cop::Base
  def_node_matcher :puts_call?, "(send nil? :puts ...)"
  def_node_search :contains_puts?, "(send nil? :puts ...)"

  def on_send(node)
    add_offense(node) if puts_call?(node)
  end
end
~~~

this compiler will produce the RBI file `no_puts.rbi` with the following content:

~~~rbi
# no_puts.rbi
# typed: true
class NoPuts
  sig { params(node: ::RuboCop::AST::Node, block: T.untyped).returns(T.nilable(TrueClass)) }
  def contains_puts?(node, &block); end

  sig { params(node: T.nilable(::RuboCop::AST::Node), block: T.untyped).returns(T.untyped) }
  def puts_call?(node = T.unsafe(nil), &block); end
end
~~~

Positional (`%1`) and keyword (`%name`) parameters of a pattern become untyped parameters of the method.
For a pattern with keyword defaults, the `without_defaults_*` method that RuboCop defines is included too.

Methods that are defined in gems are skipped, since the RBI files of those gems already declare them.
