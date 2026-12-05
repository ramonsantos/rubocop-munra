# frozen_string_literal: true

# When a group has a `when success` or `when error` context, sibling
# `context` blocks must use only those two names.
#
# @example
#   # bad
#   RSpec.describe FooService do
#     describe '.call' do
#       context 'when success' do
#         it { }
#       end
#
#       context 'when validation fails' do
#         it { }
#       end
#     end
#   end
#
#   # good
#   RSpec.describe FooService do
#     describe '.call' do
#       context 'when success' do
#         it { }
#       end
#
#       context 'when error' do
#         it { }
#       end
#     end
#   end
#
#   # good
#   RSpec.describe FooService do
#     context 'when logged in' do
#       it { }
#     end
#
#     context 'when logged out' do
#       it { }
#     end
#   end
class RuboCop::Cop::Munra::SuccessErrorSiblings < RuboCop::Cop::Base
  include RuboCop::Cop::Munra::RSpecHelpers

  MSG = 'Sibling `context` blocks must be `when success` or `when error` only.'

  SUCCESS_ERROR = ['when success', 'when error'].freeze

  def on_block(node)
    return unless example_group?(node)
    return unless restricted_sibling_contexts?(node)

    block_statement_children(node).each do |child|
      next unless context_block?(child)
      next if SUCCESS_ERROR.include?(context_name(child))

      add_offense(child)
    end
  end

  private

  def restricted_sibling_contexts?(node)
    block_statement_children(node).any? do |child|
      context_block?(child) && SUCCESS_ERROR.include?(context_name(child))
    end
  end

  def context_block?(node)
    return false unless node.block_type?

    send = node.send_node
    return false unless send

    send.method_name == :context
  end

  def context_name(node)
    node.send_node.arguments.first&.value&.to_s
  end
end
