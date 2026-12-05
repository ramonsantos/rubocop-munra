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
#   it_behaves_like 'a model'
#
#   # good
#   it 'validates presence' do
#     expect(record).to validate_presence_of(:name)
#   end
class RuboCop::Cop::Munra::NoSharedExamples < RuboCop::Cop::Base
  MSG = 'Do not use shared examples or shared contexts in specs.'

  FORBIDDEN = %i[
    shared_examples shared_examples_for shared_context
    it_behaves_like it_should_behave_like include_examples include_context
  ].freeze

  def on_send(node)
    return unless FORBIDDEN.include?(node.method_name)
    return unless rspec_send?(node)

    add_offense(node)
  end

  private

  def rspec_send?(node)
    node.receiver.nil? || (node.receiver.send_type? && %i[describe context].include?(node.receiver.method_name))
  end
end
