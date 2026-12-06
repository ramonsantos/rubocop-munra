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
    return unless model_with_email?(node)
    return if devise_validatable?(node)
    return if validates_with_email_format?(node)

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

  def model_with_email?(node)
    attribute = email_attribute
    node.each_descendant(:send).any? do |send|
      next false unless send.method_name == :validates

      send.arguments.any? do |arg|
        arg.sym_type? && arg.value == attribute
      end
    end
  end

  def devise_validatable?(node)
    skip_module = devise_skip_module
    node.each_descendant(:send).any? do |send|
      next false unless send.method_name == :devise

      send.arguments.any? { |arg| arg.sym_type? && arg.value == skip_module }
    end
  end

  def validates_with_email_format?(node)
    validator = email_validator
    node.each_descendant(:send).any? do |send|
      next false unless send.method_name == :validates_with

      send.arguments.any? do |arg|
        arg.const_type? && arg.source == validator
      end
    end
  end
end
