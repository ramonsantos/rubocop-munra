# frozen_string_literal: true

# Prefer `validates_with` over an inline `validate`.
#
# @example
#   # bad
#   validate :check_foo
#
#   # good
#   validates_with FooValidator
class RuboCop::Cop::Munra::NoInlineValidation < RuboCop::Cop::Base
  MSG = 'Use a validator class with `validates_with` instead of `validate`.'

  RESTRICT_ON_SEND = %i[validate].freeze

  def on_send(node)
    return unless node.receiver.nil?

    add_offense(node)
  end
end
