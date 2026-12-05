# frozen_string_literal: true

module RuboCop
  module Cop
    module Munra
      module TransactionBlockMixin
        TRANSACTION_METHODS = %i[transaction with_lock].freeze

        private

        def transaction_block?(block_node)
          send = block_node.send_node
          return false unless send

          TRANSACTION_METHODS.include?(send.method_name) && transaction_receiver?(send.receiver)
        end

        def transaction_receiver?(receiver)
          return true if receiver.nil?

          receiver.const_type? || receiver.send_type?
        end

        def direct_transaction_block_for(node)
          node.each_ancestor(:block).find { |block| transaction_block?(block) }
        end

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