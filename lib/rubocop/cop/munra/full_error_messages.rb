# frozen_string_literal: true

# Assert the full error set with `eq`, not `include`.
#
# @example
#   # bad
#   expect(record.errors[:name]).to include('is invalid')
#
#   # good
#   expect(record.errors[:name]).to eq(['is invalid'])
class RuboCop::Cop::Munra::FullErrorMessages < RuboCop::Cop::Base
  MSG = 'Assert the full error message set with `eq`, not `include`.'

  def on_send(node)
    return unless errors_include_expectation?(node)

    add_offense(node)
  end

  private

  def errors_include_expectation?(node)
    return false unless node.method_name == :to
    return false unless include_matcher?(node.arguments.first)

    subject = expectation_subject(node.receiver)
    subject && errors_accessor?(subject)
  end

  def expectation_subject(receiver)
    return receiver unless receiver&.send_type? && receiver.method_name == :expect

    receiver.first_argument
  end

  def errors_accessor?(node)
    return false unless node&.send_type?
    return true if node.method_name == :errors

    node.method_name == :[] && errors_accessor?(node.receiver)
  end

  def include_matcher?(arg)
    arg&.send_type? && %i[include].include?(arg.method_name)
  end
end
