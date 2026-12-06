# frozen_string_literal: true

# `address_state` (or the configured Attribute) must validate inclusion in
# `BrazilianState::CODES` (or the configured InclusionConstant).
#
# @example
#   # bad
#   class Foo < ApplicationRecord
#     validates :address_state, presence: true
#   end
#
#   # good
#   class Foo < ApplicationRecord
#     validates :address_state, presence: true, inclusion: { in: BrazilianState::CODES }
#   end
class RuboCop::Cop::Munra::BrazilianStateInclusion < RuboCop::Cop::Base
  MSG = '`%<attribute>s` must validate inclusion in `%<inclusion_constant>s`.'

  RESTRICT_ON_SEND = [:validates].freeze

  def on_send(node)
    return unless validates_state_attribute?(node)
    return if state_inclusion?(node)

    add_offense(node, message: format(MSG, attribute: state_attribute, inclusion_constant: inclusion_constant))
  end

  private

  def state_attribute
    cop_config.fetch('Attribute', 'address_state').to_sym
  end

  def inclusion_constant
    cop_config.fetch('InclusionConstant', 'BrazilianState::CODES')
  end

  def validates_state_attribute?(node)
    attribute = state_attribute
    node.arguments.any? { |arg| arg.sym_type? && arg.value == attribute }
  end

  def state_inclusion?(node)
    node.arguments.any? { |arg| inclusion_option?(arg) }
  end

  def inclusion_option?(arg)
    return false unless arg.hash_type?

    arg.pairs.any? { |pair| inclusion_pair?(pair) }
  end

  def inclusion_pair?(pair)
    return false unless pair.key.sym_type? && pair.key.value == :inclusion

    inclusion_value?(pair.value)
  end

  def inclusion_value?(value)
    return false unless value.hash_type?

    constant = inclusion_constant
    value.pairs.any? do |inclusion_pair|
      inclusion_pair.value.const_type? && inclusion_pair.value.source == constant
    end
  end
end
