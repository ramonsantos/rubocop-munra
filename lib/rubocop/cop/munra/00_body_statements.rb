# frozen_string_literal: true

# Unwraps a class, module, or block body into a list of statements.
#
# Not a cop. Shared by {ClassBodyHelper} and {RSpecHelpers} so both keep one
# begin / single-child implementation.
module RuboCop::Cop::Munra::BodyStatements
  module_function

  # @param node [RuboCop::AST::Node] a node that responds to `#body`
  # @return [Array<RuboCop::AST::Node>]
  def for(node)
    body = node.body
    return [] unless body

    if body.begin_type?
      body.children
    else
      [body]
    end
  end
end
