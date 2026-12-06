# frozen_string_literal: true

# Digit attributes must use `normalizes_digits_only` instead of hand-written
# `before_validation` callbacks.
#
# When a model validates a configured digit attribute (`cpf`, `phone`,
# `address_zip_code` by default), it must also call the configured normalizer
# method for that attribute. Manual `before_validation :normalize_*` callbacks
# are flagged as well.
#
# @example
#   # bad
#   class Foo < ApplicationRecord
#     validates :cpf, presence: true
#     before_validation :normalize_cpf
#   end
#
#   # bad
#   class Foo < ApplicationRecord
#     validates :cpf, presence: true
#   end
#
#   # good
#   class Foo < ApplicationRecord
#     validates :cpf, presence: true
#     normalizes_digits_only :cpf
#   end
class RuboCop::Cop::Munra::DigitsOnlyAttributes < RuboCop::Cop::Base
  MSG_NORMALIZE = 'Use `%<normalizer>s` for `:%<attr>s` instead of manual callbacks.'
  MSG_MISSING = 'Include `%<normalizer>s :%<attr>s` when validating `:%<attr>s`.'

  def on_class(node)
    digit_attrs = digit_attributes_in_class(node)
    return if digit_attrs.empty?

    check_manual_callbacks(node)
    check_normalizes_digits_only(node, digit_attrs)
  end

  private

  def digit_attributes
    cop_config.fetch('Attributes', ['cpf', 'phone', 'address_zip_code']).map(&:to_sym)
  end

  def normalizer_method
    cop_config.fetch('NormalizerMethod', 'normalizes_digits_only')
  end

  def normalizer_method_name
    normalizer_method.to_sym
  end

  def manual_callback_pattern
    names = digit_attributes.map { |attr| Regexp.escape(attr.to_s) }.join('|')
    /\Anormalize_(?:#{names})\z/
  end

  def digit_attributes_in_class(node)
    digit_attributes.select do |attr|
      model_validates_attribute?(node, attr)
    end
  end

  def model_validates_attribute?(node, attr)
    node.each_descendant(:send).any? do |send|
      next false unless [:validates, :validates_with].include?(send.method_name)

      send.arguments.first&.sym_type? && send.arguments.first.value == attr
    end
  end

  def check_manual_callbacks(node)
    pattern = manual_callback_pattern
    node.each_descendant(:send) do |send|
      next unless send.method_name == :before_validation

      symbol = send.arguments.first
      next unless symbol&.sym_type?
      next unless symbol.value.to_s.match?(pattern)

      add_offense(send, message: format(MSG_NORMALIZE, attr: symbol.value, normalizer: normalizer_method))
    end
  end

  def check_normalizes_digits_only(node, digit_attrs)
    normalized = normalized_digit_attributes(node)
    digit_attrs.each do |attr|
      next if normalized.include?(attr)

      add_offense(node.identifier, message: format(MSG_MISSING, attr: attr, normalizer: normalizer_method))
    end
  end

  def normalized_digit_attributes(node)
    method_name = normalizer_method_name
    node.each_descendant(:send).flat_map do |send|
      next [] unless send.method_name == method_name

      send.arguments.select(&:sym_type?).map(&:value)
    end
  end
end
