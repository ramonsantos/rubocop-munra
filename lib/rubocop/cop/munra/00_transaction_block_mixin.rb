# frozen_string_literal: true

# Detects `return` and `next` written directly inside a transaction block.
#
# Not a cop. `transaction` and `with_lock` blocks are recognized when the
# receiver is omitted or is any non-literal node (local, ivar, `self`,
# constant, call, safe navigation, and so on). `block`, `numblock`, and
# `itblock` nodes are considered. `break` and `throw` are out of scope.
module RuboCop::Cop::Munra::TransactionBlockMixin
  # Fallback method names when the including cop has no YAML override.
  TRANSACTION_METHODS = [:transaction, :with_lock].freeze
  BLOCK_TYPES = [:block, :numblock, :itblock].freeze

  private

  # @return [Array<Symbol>]
  def transaction_methods
    if respond_to?(:cop_config, true) && cop_config['TransactionMethods']
      Array(cop_config['TransactionMethods']).map(&:to_sym)
    else
      TRANSACTION_METHODS
    end
  end

  # @param block_node [RuboCop::AST::Node]
  # @return [Boolean] true when the block is a transaction or `with_lock`
  def transaction_block?(block_node)
    return false unless BLOCK_TYPES.include?(block_node.type)

    send = block_node.send_node
    return false unless send

    transaction_methods.include?(send.method_name) && transaction_receiver?(send.receiver)
  end

  # @param receiver [RuboCop::AST::Node, nil]
  # @return [Boolean]
  def transaction_receiver?(receiver)
    return true if receiver.nil?

    !receiver.literal?
  end

  # Nearest ancestor block that is a transaction, if any.
  #
  # @param node [RuboCop::AST::Node]
  # @return [RuboCop::AST::Node, nil]
  def direct_transaction_block_for(node)
    node.each_ancestor(*BLOCK_TYPES).find { |block| transaction_block?(block) }
  end

  # @param node [RuboCop::AST::Node] a `return` or `next` node
  # @return [Boolean] true when that node sits in the transaction body, not inside a nested block
  def exit_in_direct_transaction_body?(node)
    return false unless [:return, :next].include?(node.type)

    transaction_block = direct_transaction_block_for(node)
    return false unless transaction_block

    innermost_block = node.each_ancestor(*BLOCK_TYPES).first
    innermost_block == transaction_block
  end
end
