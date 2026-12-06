# frozen_string_literal: true

# Flags `return true` when a configured blank attribute guard is present — blank must deny.
#
# @example
#   # bad
#   return true if record.account_id.blank?
#
#   # bad
#   return true unless record.employee_id.present?
#
#   # good
#   return false if record.account_id.blank?
#
#   # good
#   return true if same_account?
class RuboCop::Cop::Munra::PolicyBlankDeny < RuboCop::Cop::Base
  MSG = 'Do not `return true` when %<attributes>s is blank; blank must deny access.'

  def on_return(node)
    return unless returns_true?(node)
    return unless blank_id_guard?(node)

    add_offense(node, message: offense_message)
  end

  private

  def blank_attributes
    cop_config.fetch('BlankAttributes', %w[account_id employee_id]).map(&:to_sym)
  end

  def offense_message
    formatted = blank_attributes.map { |attr| "`#{attr}`" }.join(' or ')
    format(MSG, attributes: formatted)
  end

  def returns_true?(node)
    child = node.children.first
    child&.true_type?
  end

  def blank_id_guard?(node)
    if_node = node.parent
    return false unless if_node&.if_type?
    return false unless if_node.if? || if_node.unless?

    condition = if_node.condition
    return false unless condition

    blank_id_condition?(condition, negate: if_node.unless?)
  end

  def blank_id_condition?(node, negate: false)
    case node.type
    when :begin, :and, :or
      node.children.any? { |child| blank_id_condition?(child, negate: negate) }
    when :send
      blank_id_send?(node, negate: negate)
    else
      false
    end
  end

  def blank_id_send?(node, negate:)
    return id_blank_predicate?(node) unless negate
    return id_blank_predicate?(node.receiver) if node.method_name == :! && node.receiver

    id_present_predicate?(node)
  end

  def id_blank_predicate?(node)
    return false unless node&.send_type?
    return false unless %i[blank? nil?].include?(node.method_name)

    blank_attribute_receiver?(node.receiver)
  end

  def id_present_predicate?(node)
    return false unless node&.send_type?
    return false unless node.method_name == :present?

    blank_attribute_receiver?(node.receiver)
  end

  def blank_attribute_receiver?(receiver)
    return false unless receiver

    attributes = blank_attributes
    return true if receiver.send_type? && attributes.include?(receiver.method_name)

    receiver.csend_type? && attributes.include?(receiver.method_name)
  end
end
