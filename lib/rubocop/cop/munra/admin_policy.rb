# frozen_string_literal: true

# Ensures admin policies inherit the configured base class and do not
# redefine forbidden predicate methods or an unrestricted `resolve`.
#
# @example
#   # bad
#   class Admin::FooPolicy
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
    cop_config.fetch('ForbiddenMethods', %w[new? edit? secretary? teacher? same_account?]).map(&:to_sym)
  end

  def admin_policy_class?(node)
    name = node.identifier.source
    return false unless name.end_with?('Policy')
    return false if name.end_with?('ApplicationPolicy')

    name == 'Admin' || name.start_with?('Admin::') || name.split('::').include?('Admin')
  end

  def check_superclass(node)
    parent = node.parent_class
    return if parent&.const_type? && parent.source == expected_superclass

    add_offense(node.identifier, message: format(MSG_SUPER, superclass: expected_superclass))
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
    allowed = cop_config.fetch('AllowedResolveFiles', [])
    allowed.include?(File.basename(processed_source.file_path))
  end
end
