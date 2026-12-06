# frozen_string_literal: true

# A model with an `email` attribute must validate it with `EmailFormatValidator`
# (unless Devise `:validatable` is enabled).
#
# Detection is based on `validates :email` (or the configured Attribute) in the
# class body. Schema-only / DB columns without a `validates` call are out of scope.
#
# @example
#   # bad
#   class Foo < ApplicationRecord
#     validates :email, presence: true
#   end
#
#   # good
#   class Foo < ApplicationRecord
#     validates :email, presence: true
#     validates_with EmailFormatValidator
#   end
#
#   # good
#   class User < ApplicationRecord
#     devise :database_authenticatable, :validatable
#   end
class RuboCop::Cop::Munra::EmailFormat < RuboCop::Cop::Base
  MSG = 'Models with an %<attribute>s attribute need `validates_with %<validator>s` (unless using Devise :%<devise_module>s).'

  def on_class(node)
    flags = class_flags(node)
    return unless flags[:has_email]
    return if flags[:devise_validatable]
    return if flags[:email_validator]

    add_offense(node.identifier, message: format(MSG, **message_interpolations))
  end

  private

  def email_attribute
    cop_config.fetch('Attribute', 'email').to_sym
  end

  def email_validator
    cop_config.fetch('Validator', 'EmailFormatValidator')
  end

  def devise_skip_module
    cop_config.fetch('DeviseSkipModule', 'validatable').to_sym
  end

  def message_interpolations
    {
      attribute: email_attribute,
      validator: email_validator,
      devise_module: devise_skip_module
    }
  end

  def class_flags(node)
    flags = { has_email: false, devise_validatable: false, email_validator: false }
    node.each_descendant(:send) { |send| update_class_flags(flags, send) }
    flags
  end

  def update_class_flags(flags, send)
    case send.method_name
    when :validates
      flags[:has_email] ||= argument_symbol?(send, email_attribute)
    when :devise
      flags[:devise_validatable] ||= argument_symbol?(send, devise_skip_module)
    when :validates_with
      flags[:email_validator] ||= validates_with_constant?(send, email_validator)
    end
  end

  def argument_symbol?(send, value)
    send.arguments.any? { |arg| arg.sym_type? && arg.value == value }
  end

  def validates_with_constant?(send, validator)
    send.arguments.any? { |arg| arg.const_type? && arg.source == validator }
  end
end
