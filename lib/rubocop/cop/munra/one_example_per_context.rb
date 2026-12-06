# frozen_string_literal: true

# Allow only one `it` / `specify` per `describe` / `context`.
#
# Wrap additional examples in their own grouping blocks.
#
# @example
#   # bad
#   RSpec.describe Foo do
#     context 'when foo' do
#       it 'does one thing' do
#       end
#
#       it 'does another thing' do
#       end
#     end
#   end
#
#   # good
#   RSpec.describe Foo do
#     context 'when foo' do
#       context 'when doing one thing' do
#         it 'does one thing' do
#         end
#       end
#
#       context 'when doing another thing' do
#         it 'does another thing' do
#         end
#       end
#     end
#   end
#
#   # good
#   RSpec.describe Foo do
#     context 'when foo' do
#       it 'does one thing' do
#       end
#     end
#   end
class RuboCop::Cop::Munra::OneExamplePerContext < RuboCop::Cop::Base
  include RuboCop::Cop::Munra::RSpecHelpers

  MSG = 'Only one `it` / `specify` is allowed per `describe` / `context`.'

  def on_block(node)
    return unless example_group?(node)

    examples = block_statement_children(node).select { |child| example?(child) }
    return if examples.size <= 1

    examples.drop(1).each { |example| add_offense(example) }
  end
end
