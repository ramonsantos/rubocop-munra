# frozen_string_literal: true

# Ensures admin policies inherit the configured base class and do not
# redefine forbidden predicate methods or an unrestricted `resolve`.
#
# Recognizes both `class Admin::FooPolicy` and `module Admin; class FooPolicy`.
#
# @example
#   # bad
#   class Admin::FooPolicy
#   end
#
#   # bad
#   module Admin
#     class FooPolicy
#     end
#   end
#
#   # bad
#   class Admin::FooPolicy < Admin::ApplicationPolicy
#     def new?
#       true
#     end
#   end
#
#   # bad
#   class Admin::FooPolicy < Admin::ApplicationPolicy
#     def resolve
#       scope.all
#     end
#   end
#
#   # good
#   class Admin::FooPolicy < Admin::ApplicationPolicy
#   end
#
#   # good
#   module Admin
#     class FooPolicy < ApplicationPolicy
#     end
#   end
class RuboCop::Cop::Munra::AdminPolicy < RuboCop::Cop::Base
  MSG_SUPER = 'Admin policies must inherit from `%<superclass>s`.'
  MSG_FORBIDDEN_METHOD = 'Do not redefine `%<method>s` in admin policies.'
  MSG_RESOLVE = 'Define custom `resolve` only in `AllowedResolveFiles`.'

  def on_class(node)
    return unless admin_policy_class?(node)

    check_superclass(node)
    check_forbidden_methods(node)
    check_resolve_method(node)
  end

  private

  def expected_superclass
    cop_config.fetch('ExpectedSuperclass', 'Admin::ApplicationPolicy')
  end

  def forbidden_methods
    cop_config.fetch('ForbiddenMethods', ['new?', 'edit?']).map(&:to_sym)
  end

  def admin_policy_class?(node)
    short_name = class_short_name(node)
    return false unless short_name.end_with?('Policy')
    return false if short_name.end_with?('ApplicationPolicy')

    qualified = qualified_class_name(node)
    qualified == 'Admin' || qualified.start_with?('Admin::') || qualified.split('::').include?('Admin')
  end

  def class_short_name(node)
    node.identifier.source.split('::').last
  end

  def qualified_class_name(node)
    (module_nesting(node) + [node.identifier.source]).join('::')
  end

  def module_nesting(node)
    node.each_ancestor(:module).map { |mod| mod.identifier.source }.reverse
  end

  def check_superclass(node)
    parent = node.parent_class
    return if parent&.const_type? && superclass_matches?(node, parent)

    add_offense(node.identifier, message: format(MSG_SUPER, superclass: expected_superclass))
  end

  def superclass_matches?(class_node, parent)
    expected = expected_superclass
    return true if parent.source == expected
    return false unless expected.include?('::')

    short = expected.split('::').last
    return false unless parent.source == short

    expected_modules = expected.split('::')[0...-1]
    module_nesting(class_node).take(expected_modules.size) == expected_modules
  end

  def check_forbidden_methods(node)
    node.each_descendant(:def).each do |def_node|
      next unless forbidden_methods.include?(def_node.method_name)

      add_offense(def_node, message: format(MSG_FORBIDDEN_METHOD, method: def_node.method_name))
    end
  end

  def check_resolve_method(node)
    node.each_descendant(:def).each do |def_node|
      next unless def_node.method_name == :resolve
      next if allowed_resolve_file?

      add_offense(def_node, message: MSG_RESOLVE)
    end
  end

  def allowed_resolve_file?
    allowed = Array(cop_config.fetch('AllowedResolveFiles', []))
    return false if allowed.empty?

    path = relative_file_path
    allowed.any? { |entry| path == entry.to_s.delete_prefix('./') }
  end

  def relative_file_path
    absolute = File.expand_path(processed_source.file_path.to_s)
    RuboCop::PathUtil.relative_path(absolute).delete_prefix('./')
  end
end
