# frozen_string_literal: true

# When a group has a `when success` or `when error` context, sibling
# `context` blocks must use only those configured names.
#
# Non-literal context descriptions are ignored (neither triggers nor
# offenses).
#
# @example
#   # bad
#   RSpec.describe FooService do
#     describe '.call' do
#       context 'when success' do
#         it 'works' do
#         end
#       end
#
#       context 'when validation fails' do
#         it 'fails' do
#         end
#       end
#     end
#   end
#
#   # good
#   RSpec.describe FooService do
#     describe '.call' do
#       context 'when success' do
#         it 'works' do
#         end
#       end
#
#       context 'when error' do
#         it 'fails' do
#         end
#       end
#     end
#   end
#
#   # good
#   RSpec.describe FooService do
#     context 'when logged in' do
#       it 'works' do
#       end
#     end
#
#     context 'when logged out' do
#       it 'works' do
#       end
#     end
#   end
class RuboCop::Cop::Munra::SuccessErrorSiblings < RuboCop::Cop::Base
  include RuboCop::Cop::Munra::RSpecHelpers

  MSG = 'Sibling `context` blocks must be `when success` or `when error` only.'

  def on_block(node)
    return unless example_group?(node)
    return unless restricted_sibling_contexts?(node)

    block_statement_children(node).each do |child|
      next unless context_block?(child)

      name = context_name(child)
      next if name.nil?
      next if allowed_context_names.include?(name)

      add_offense(child)
    end
  end

  private

  def allowed_context_names
    Array(cop_config.fetch('AllowedContextNames', ['when success', 'when error'])).map(&:to_s)
  end

  def restricted_sibling_contexts?(node)
    block_statement_children(node).any? do |child|
      context_block?(child) && allowed_context_names.include?(context_name(child))
    end
  end

  def context_block?(node)
    return false unless node.block_type?
    return false unless node.send_node

    send = node.send_node
    send.receiver.nil? && send.method_name == :context
  end

  def context_name(node)
    argument = node.send_node.arguments.first
    return unless argument
    return unless argument.str_type? || argument.sym_type?

    argument.value.to_s
  end
end
