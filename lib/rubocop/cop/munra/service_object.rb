# frozen_string_literal: true

# Ensures `*Service` classes inherit from the configured base, do not redefine
# `self.call`, and keep instance `call` private when required.
#
# @example
#   # bad
#   class FooService
#   end
#
#   # bad
#   class FooService < ApplicationService
#     def self.call(*)
#       new.call
#     end
#
#     private
#
#     def call; end
#   end
#
#   # bad
#   class FooService < ApplicationService
#     def call; end
#   end
#
#   # good
#   class FooService < ApplicationService
#     private
#
#     def call; end
#   end
class RuboCop::Cop::Munra::ServiceObject < RuboCop::Cop::Base
  include RuboCop::Cop::Munra::ClassBodyHelper

  MSG_NAME = 'Service class name must end with `%<suffix>s`.'
  MSG_SUPER = 'Service must inherit from `%<superclass>s`.'
  MSG_SELF_CALL = 'Do not redefine `self.call`; use `%<superclass>s.call`.'
  MSG_CALL_PUBLIC = '`call` must be declared below `private`.'

  def on_class(node)
    suffix = expected_suffix
    class_name = node.identifier.short_name
    return unless class_name.to_s.end_with?(suffix)
    return if base_service_class?(node)

    check_superclass(node)
    check_self_call(node)
    check_call_visibility(node) if require_private_call?
  end

  private

  def expected_suffix
    cop_config.fetch('ExpectedSuffix', 'Service')
  end

  def expected_superclass
    cop_config.fetch('ExpectedSuperclass', 'ApplicationService')
  end

  def require_private_call?
    cop_config.fetch('RequirePrivateCall', true)
  end

  def check_superclass(node)
    parent = node.parent_class
    return if parent&.const_type? && superclass_matches?(parent)

    add_offense(node.identifier, message: format(MSG_SUPER, superclass: expected_superclass))
  end

  def superclass_matches?(parent)
    expected = expected_superclass
    return parent.source == expected if expected.include?('::')

    parent.short_name.to_s == expected
  end

  def check_self_call(node)
    node.each_descendant(:defs) do |defs|
      next unless defs.method_name == :call

      add_offense(defs, message: format(MSG_SELF_CALL, superclass: expected_superclass))
    end
  end

  def check_call_visibility(node)
    call_def = find_call_method(node)
    return unless call_def
    return if call_declared_private?(node, call_def)

    add_offense(call_def, message: MSG_CALL_PUBLIC)
  end

  def find_call_method(node)
    class_body_statements(node).each do |child|
      return child if call_def?(child)

      inline = private_inline_call(child)
      return inline if inline
    end
    nil
  end

  def call_def?(node)
    node.def_type? && node.method_name == :call
  end

  def private_inline_call(node)
    return unless node.send_type? && node.method_name == :private

    node.arguments.find { |arg| call_def?(arg) }
  end

  def call_declared_private?(class_node, call_def)
    return true if private_inline_def?(call_def)

    visibility = :public
    class_body_statements(class_node).each do |child|
      return true if private_call_symbol?(child)

      visibility = update_visibility(child, visibility)
      return true if child == call_def && visibility == :private
    end

    false
  end

  def private_inline_def?(call_def)
    parent = call_def.parent
    parent.is_a?(RuboCop::AST::SendNode) && parent.method_name == :private
  end

  def private_call_symbol?(child)
    child.send_type? && child.method_name == :private && child.arguments.any? { |arg| arg.sym_type? && arg.value == :call }
  end

  def base_service_class?(node)
    node.identifier.source == expected_superclass
  end

  def update_visibility(child, visibility)
    return visibility unless child.send_type? && child.arguments.empty?

    case child.method_name
    when :private then :private
    when :protected then :protected
    when :public then :public
    else visibility
    end
  end
end
