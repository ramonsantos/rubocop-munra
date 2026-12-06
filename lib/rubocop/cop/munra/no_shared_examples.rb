# frozen_string_literal: true

# Disallows shared examples and shared contexts.
#
# Prefer inlined examples over `shared_examples`, `shared_context`, and the
# related inclusion helpers.
#
# @example
#   # bad
#   shared_examples 'a model' do
#   end
#
#   # bad
#   RSpec.shared_examples 'a model' do
#   end
#
#   # bad
#   it_behaves_like 'a model'
#
#   # good
#   it 'validates presence' do
#     expect(record).to validate_presence_of(:name)
#   end
class RuboCop::Cop::Munra::NoSharedExamples < RuboCop::Cop::Base
  MSG = 'Do not use shared examples or shared contexts in specs.'

  RESTRICT_ON_SEND = [
    :shared_examples,
    :shared_examples_for,
    :shared_context,
    :it_behaves_like,
    :it_should_behave_like,
    :include_examples,
    :include_context
  ].freeze

  def on_send(node)
    return unless forbidden_methods.include?(node.method_name)
    return unless rspec_send?(node)

    add_offense(node)
  end

  private

  def forbidden_methods
    Array(
      cop_config.fetch(
        'ForbiddenMethods', [
          'shared_examples',
          'shared_examples_for',
          'shared_context',
          'it_behaves_like',
          'it_should_behave_like',
          'include_examples',
          'include_context'
        ]
      )
    ).map(&:to_sym)
  end

  def rspec_send?(node)
    receiver = node.receiver
    return true if receiver.nil?
    return true if receiver.const_type? && receiver.short_name == :RSpec

    receiver.send_type? && [:describe, :context].include?(receiver.method_name)
  end
end
