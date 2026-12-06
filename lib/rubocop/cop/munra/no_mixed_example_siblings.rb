# frozen_string_literal: true

# Do not mix an `it` / `specify` / `example` with a sibling `context` or
# `describe`. Wrap the bare example in its own grouping block.
#
# @example
#   # bad
#   RSpec.describe FooJob do
#     context 'when success' do
#       it 'performs the job' do
#       end
#
#       context 'when broadcasting feedback' do
#         it 'broadcasts a toast' do
#         end
#       end
#     end
#   end
#
#   # good
#   RSpec.describe FooJob do
#     context 'when success' do
#       context 'when performing the job' do
#         it 'performs the job' do
#         end
#       end
#
#       context 'when broadcasting feedback' do
#         it 'broadcasts a toast' do
#         end
#       end
#     end
#   end
#
#   # good
#   RSpec.describe FooJob do
#     context 'when success' do
#       it 'performs the job' do
#       end
#     end
#   end
class RuboCop::Cop::Munra::NoMixedExampleSiblings < RuboCop::Cop::Base
  include RuboCop::Cop::Munra::RSpecHelpers

  MSG = 'Do not place `it` / `specify` as a sibling of `context` / `describe`. Wrap the example in a `context`.'

  def on_block(node)
    return unless example_group?(node)

    children = block_statement_children(node)
    examples = children.select { |child| example?(child) }
    nested_groups = children.select { |child| example_group?(child) }
    return if examples.empty? || nested_groups.empty?

    examples.each { |example| add_offense(example) }
  end
end
