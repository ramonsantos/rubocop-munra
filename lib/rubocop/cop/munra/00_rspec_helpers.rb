# frozen_string_literal: true

module RuboCop
  module Cop
    module Munra
      # Predicates for RSpec example groups, examples, and `let` blocks.
      #
      # Not a cop. Cops that inspect spec structure include this module
      # instead of reimplementing the same node checks.
      module RSpecHelpers
        # Example-group method names treated as a group.
        EXAMPLE_GROUP_METHODS = %i[describe context].freeze
        # Example method names treated as one example.
        EXAMPLE_METHODS = %i[it specify example].freeze
        # Memoized helper method names.
        LET_METHODS = %i[let let!].freeze

        private

        # @param node [RuboCop::AST::Node]
        # @return [Boolean] true for a `describe` or `context` block
        def example_group?(node)
          return false unless node.block_type?

          send = node.send_node
          return false unless send

          EXAMPLE_GROUP_METHODS.include?(send.method_name)
        end

        # @param node [RuboCop::AST::Node]
        # @return [Boolean] true for an `it`, `specify`, or `example` block with no receiver
        def example?(node)
          return false unless node.block_type?

          send = node.send_node
          return false unless send
          return false unless send.receiver.nil?

          EXAMPLE_METHODS.include?(send.method_name)
        end

        # @param node [RuboCop::AST::Node]
        # @return [Boolean] true for a `let` or `let!` block with no receiver
        def let?(node)
          return false unless node.block_type?

          send = node.send_node
          return false unless send
          return false unless send.receiver.nil?

          LET_METHODS.include?(send.method_name)
        end

        # Direct children of a block body.
        #
        # @param node [RuboCop::AST::Node] a block node
        # @return [Array<RuboCop::AST::Node>]
        def block_statement_children(node)
          body = node.body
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
