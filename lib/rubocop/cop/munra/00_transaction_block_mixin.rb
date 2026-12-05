# frozen_string_literal: true

module RuboCop
  module Cop
    module Munra
      # Detects `return` and `next` written directly inside a transaction block.
      #
      # Not a cop. `transaction` and `with_lock` blocks are recognized when the
      # receiver is omitted, a constant, or a method call.
      module TransactionBlockMixin
        # Method names that open a transaction block.
        TRANSACTION_METHODS = %i[transaction with_lock].freeze

        private

        # @param block_node [RuboCop::AST::Node]
        # @return [Boolean] true when the block is a transaction or `with_lock`
        def transaction_block?(block_node)
          send = block_node.send_node
          return false unless send

          TRANSACTION_METHODS.include?(send.method_name) && transaction_receiver?(send.receiver)
        end

        # @param receiver [RuboCop::AST::Node, nil]
        # @return [Boolean]
        def transaction_receiver?(receiver)
          return true if receiver.nil?

          receiver.const_type? || receiver.send_type?
        end

        # Nearest ancestor block that is a transaction, if any.
        #
        # @param node [RuboCop::AST::Node]
        # @return [RuboCop::AST::Node, nil]
        def direct_transaction_block_for(node)
          node.each_ancestor(:block).find { |block| transaction_block?(block) }
        end

        # @param node [RuboCop::AST::Node] a `return` or `next` node
        # @return [Boolean] true when that node sits in the transaction body, not inside a nested block
        def exit_in_direct_transaction_body?(node)
          return false unless %i[return next].include?(node.type)

          transaction_block = direct_transaction_block_for(node)
          return false unless transaction_block

          innermost_block = node.each_ancestor(:block).first
          innermost_block == transaction_block
        end
      end
    end
  end
end
