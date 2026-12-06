# frozen_string_literal: true

# Disallows `return` and `next` inside a transaction block.
#
# Abort the transaction with `raise ActiveRecord::Rollback` instead.
# `break` and `throw` are out of scope for this cop.
#
# @example
#   # bad
#   ApplicationRecord.transaction do
#     return false
#   end
#
#   # bad
#   record.with_lock do
#     next if skip?
#   end
#
#   # good
#   ApplicationRecord.transaction do
#     raise ActiveRecord::Rollback
#   end
#
#   # good
#   record.with_lock do
#     raise ActiveRecord::Rollback if skip?
#   end
class RuboCop::Cop::Munra::NoTransactionExit < RuboCop::Cop::Base
  include RuboCop::Cop::Munra::TransactionBlockMixin

  MSG = 'Do not use `%<keyword>s` in a transaction block; use `raise ActiveRecord::Rollback` to abort.'

  def on_return(node)
    register_offense(node)
  end

  def on_next(node)
    register_offense(node)
  end

  private

  def register_offense(node)
    return unless exit_in_direct_transaction_body?(node)

    add_offense(node, message: format(MSG, keyword: node.type))
  end
end
