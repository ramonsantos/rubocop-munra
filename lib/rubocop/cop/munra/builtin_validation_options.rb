# frozen_string_literal: true

# Reject custom shorthand options on `validates`.
#
# Prefer `validates_with` for custom validations instead of
# `validates :attr, foo: true`.
#
# @example
#   # bad
#   validates :name, custom: true
#
#   # good
#   validates :name, presence: true
#   validates_with CustomValidator
class RuboCop::Cop::Munra::BuiltinValidationOptions < RuboCop::Cop::Base
  # Placeholder text for readers; not passed through Kernel#format.
  MSG = 'Use `validates_with` for custom validations instead of `validates :attr, %{key}: true`.' # rubocop:disable Style/FormatStringToken

  ALLOWED_KEYS = %i[
    presence format uniqueness length numericality inclusion exclusion
    comparison acceptance confirmation absence
    allow_nil allow_blank if unless on strict message scope with conditions
  ].freeze

  RESTRICT_ON_SEND = %i[validates].freeze

  def on_send(node)
    validation_keys(node).each do |key_pair|
      next if ALLOWED_KEYS.include?(key_pair.key.value)

      add_offense(key_pair)
    end
  end

  private

  def validation_keys(node)
    node.arguments.flat_map do |arg|
      next [] unless arg.hash_type?

      arg.pairs
    end
  end
end
