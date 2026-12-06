# frozen_string_literal: true

# Enforce model spec sections `associations`, `validations`, and `scopes`
# in that order, with the expected wrappers and association context names.
#
# @example
#   # bad
#   RSpec.describe Foo, type: :model do
#     describe 'scopes' do
#     end
#   end
#
#   # bad
#   RSpec.describe Foo, type: :model do
#     context 'validations' do
#     end
#
#     context 'associations' do
#     end
#   end
#
#   # good
#   RSpec.describe Foo, type: :model do
#     context 'associations' do
#       context 'when belong_to' do
#       end
#     end
#
#     context 'validations' do
#     end
#
#     context 'scopes' do
#       describe '.active' do
#       end
#     end
#   end
class RuboCop::Cop::Munra::ModelSpecStructure < RuboCop::Cop::Base
  include RuboCop::Cop::Munra::ModelScopeNames
  include RuboCop::Cop::Munra::ModelSpecSectionChecks
  include RuboCop::Cop::Munra::RSpecHelpers

  MSG_ORDER = 'Model specs must list `associations`, `validations`, then `context \'scopes\'` before other sections.'
  MSG_SECTION_CONTEXT = 'Use `context \'%<name>s\'`, not `describe \'%<name>s\'`.'
  MSG_SCOPES_CONTEXT = 'Use `context \'scopes\'`, not `describe \'scopes\'` or `describe \'scope\'`.'
  MSG_MULTIPLE_SCOPES = 'Only one `context \'scopes\'` is allowed.'
  MSG_ASSOCIATION_CONTEXT = 'Association contexts must match `when belong_to`, `when have_many`, `when have_one`, `when have_one_attached`, or `when have_and_belong_to_many`.'
  MSG_SCOPE_AT_ROOT = 'Move `describe \'.%<name>s\'` into `context \'scopes\'`.'
  MSG_NOT_A_SCOPE = '`describe \'.%<name>s\'` inside `context \'scopes\'` must match a model `scope :%<name>s`.'

  def on_block(node)
    return unless root_example_group?(node)

    sections = top_level_sections(node)
    check_section_order(sections)
    check_ordered_section_wrappers(sections)
    check_scopes_wrappers(sections)
    check_associations_contexts(sections)
    check_scope_examples(sections)
  end

  private

  def ordered_sections
    cop_config.fetch('OrderedSections', ['associations', 'validations', 'scopes'])
  end

  def ordered_section_context_labels
    ordered_sections - ['scopes']
  end

  def root_example_group?(node)
    example_group?(node) &&
      node.each_ancestor(:block).none? { |ancestor| ancestor != node && example_group?(ancestor) }
  end

  def top_level_sections(node)
    block_statement_children(node).select { |child| section_node?(child) }
  end

  def section_node?(node)
    return false unless node.block_type?

    send = node.send_node
    return false unless send

    [:describe, :context].include?(send.method_name)
  end

  def section_label(node)
    send = node.send_node
    return unless send
    return unless [:describe, :context].include?(send.method_name)

    name = send.arguments.first&.value&.to_s
    return name if ordered_sections.include?(name)

    name if send.method_name == :describe
  end

  def check_ordered_section_wrappers(sections)
    ordered_section_context_labels.each do |label|
      sections.each do |section|
        send = section.send_node
        name = send.arguments.first&.value&.to_s
        next unless name == label
        next if send.method_name == :context

        add_offense(section, message: format(MSG_SECTION_CONTEXT, name: label))
      end
    end
  end

  def check_section_order(sections)
    sections_list = ordered_sections
    labels = sections.filter_map { |section| section_label(section) }
    ordered = labels.select { |label| sections_list.include?(label) }
    return if ordered == ordered.sort_by { |label| sections_list.index(label) }

    add_offense(sections.first, message: MSG_ORDER)
  end

  def check_scopes_wrappers(sections)
    flag_describe_scope_wrappers(sections)
    flag_duplicate_scopes_contexts(sections)
  end

  def flag_describe_scope_wrappers(sections)
    sections.each do |section|
      send = section.send_node
      name = send.arguments.first&.value&.to_s
      next unless send.method_name == :describe && ['scope', 'scopes'].include?(name)

      add_offense(section, message: MSG_SCOPES_CONTEXT)
    end
  end

  def flag_duplicate_scopes_contexts(sections)
    scopes = sections.select { |section| scopes_context?(section) }
    return if scopes.size <= 1

    scopes.each { |section| add_offense(section, message: MSG_MULTIPLE_SCOPES) }
  end

  def scopes_context?(section)
    send = section.send_node
    send.method_name == :context && send.arguments.first&.value == 'scopes'
  end

  def scope_method_name(node)
    argument = node.send_node.arguments.first
    return unless argument&.str_type?
    return unless argument.value.start_with?('.')

    argument.value.delete_prefix('.')
  end
end
