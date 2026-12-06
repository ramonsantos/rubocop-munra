# frozen_string_literal: true

# Assert the full error message set with `eq`, not `include`.
#
# Detects `expect(...).to include(...)` when the subject is an `errors`
# accessor (`errors`, `errors[:attr]`, `errors.messages`, `errors.full_messages`).
#
# @example
#   # bad
#   expect(record.errors[:name]).to include('is invalid')
#
#   # good
#   expect(record.errors[:name]).to eq(['is invalid'])
class RuboCop::Cop::Munra::FullErrorMessages < RuboCop::Cop::Base
  extend RuboCop::Cop::AutoCorrector

  MSG = 'Assert the full error message set with `eq`, not `include`.'

  RESTRICT_ON_SEND = %i[to].freeze
  ERRORS_METHODS = %i[errors messages full_messages].freeze

  def on_send(node)
    return unless errors_include_expectation?(node)

    matcher = node.arguments.first
    add_offense(node) do |corrector|
      next if matcher.arguments.empty?

      args = matcher.arguments.map(&:source).join(', ')
      corrector.replace(matcher, "eq([#{args}])")
    end
  end

  private

  def errors_include_expectation?(node)
    return false unless include_matcher?(node.arguments.first)
    return false unless expect_send?(node.receiver)

    subject = node.receiver.first_argument
    !subject.nil? && errors_accessor?(subject)
  end

  def expect_send?(receiver)
    receiver.respond_to?(:send_type?) &&
      receiver.send_type? &&
      receiver.receiver.nil? &&
      receiver.method_name == :expect
  end

  def errors_accessor?(node)
    return false unless node.respond_to?(:send_type?) && node.send_type?
    return true if ERRORS_METHODS.include?(node.method_name) && errors_root?(node)

    node.method_name == :[] && errors_accessor?(node.receiver)
  end

  def errors_root?(node)
    return true if node.method_name == :errors

    receiver = node.receiver
    receiver.respond_to?(:send_type?) && receiver.send_type? && errors_accessor?(receiver)
  end

  def include_matcher?(arg)
    arg.respond_to?(:send_type?) && arg.send_type? && arg.method_name == :include
  end
end
