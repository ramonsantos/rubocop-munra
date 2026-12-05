# frozen_string_literal: true

# Prefer `I18n.t('activerecord.attributes...')` over `human_attribute_name`.
#
# @example
#   # bad
#   Student.human_attribute_name(:name)
#
#   # good
#   I18n.t('activerecord.attributes.student.name')
class RuboCop::Cop::Munra::NoHumanAttributeName < RuboCop::Cop::Base
  MSG = 'Use `I18n.t(\'activerecord.attributes...\')` instead of `human_attribute_name`.'

  RESTRICT_ON_SEND = %i[human_attribute_name].freeze

  def on_send(node)
    return if defining_human_attribute_name?(node)

    add_offense(node)
  end

  private

  def defining_human_attribute_name?(node)
    node.each_ancestor(:defs) do |defs|
      return true if defs.method_name == :human_attribute_name
    end

    false
  end
end
