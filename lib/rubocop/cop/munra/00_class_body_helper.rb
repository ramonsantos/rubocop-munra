# frozen_string_literal: true

module RuboCop
  module Cop
    module Munra
      # Shared AST helpers for cops that walk a class or module body.
      #
      # Not a cop. Loaded before cop files because of the `00_` prefix.
      # Include this module and call {#class_body_statements}.
      module ClassBodyHelper
        private

        # Statements directly inside a class or module node.
        #
        # An empty body is `[]`. A single statement is a one-element array.
        # Several statements are the children of the implicit `begin` node.
        #
        # @param class_node [RuboCop::AST::Node] a `class` or `module` node
        # @return [Array<RuboCop::AST::Node>]
        def class_body_statements(class_node)
          body = class_node.body
          return [] unless body

          if body.begin_type?
            body.children
          else
            [body]
          end
        end
      end
    end
  end
end
