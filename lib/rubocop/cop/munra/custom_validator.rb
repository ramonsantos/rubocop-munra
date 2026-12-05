# frozen_string_literal: true

# A `*Validator` class must inherit `ActiveModel::Validator` (not
# `EachValidator`) and implement `validate`.
#
# @example
#   # bad
#   class FooValidator < ActiveModel::EachValidator
#   end
#
#   # good
#   class FooValidator < ActiveModel::Validator
#     def validate(record)
#     end
#   end
class RuboCop::Cop::Munra::CustomValidator < RuboCop::Cop::Base
  MSG_SUPER = 'Custom validators must inherit from `%<superclass>s`.'
  MSG_VALIDATE = 'Custom validators must implement `%<method>s(record)`.'

  def on_class(node)
    return unless validator_class?(node)

    check_superclass(node)
    check_validate_method(node)
  end

  private

  def required_superclass
    cop_config.fetch('RequiredSuperclass', 'ActiveModel::Validator')
  end

  def forbidden_superclass_pattern
    cop_config.fetch('ForbiddenSuperclassPattern', 'EachValidator')
  end

  def required_method
    cop_config.fetch('RequiredMethod', 'validate').to_sym
  end

  def validator_class?(node)
    node.identifier.source.end_with?('Validator')
  end

  def check_superclass(node)
    parent = node.parent_class
    return if valid_validator_superclass?(parent)

    add_offense(node.identifier, message: format(MSG_SUPER, superclass: required_superclass))
  end

  def valid_validator_superclass?(const_node)
    return false unless const_node&.const_type?
    return false if const_node.source&.include?(forbidden_superclass_pattern)
    return true if const_node.source == required_superclass
    return true if const_node.short_name.to_s.end_with?('Validator')

    false
  end

  def check_validate_method(node)
    parent = node.parent_class
    if parent&.const_type? &&
       parent.source != required_superclass &&
       parent.short_name.to_s.end_with?('Validator')
      return
    end

    method_name = required_method
    return if node.each_descendant(:def).any? { |def_node| def_node.method_name == method_name }

    add_offense(node.identifier, message: format(MSG_VALIDATE, method: method_name))
  end
end
