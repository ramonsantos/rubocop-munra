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
# rubocop:disable-next Metrics/ClassLength
class RuboCop::Cop::Munra::ModelSpecStructure < RuboCop::Cop::Base
  include RuboCop::Cop::Munra::RSpecHelpers

  MSG_ORDER = 'Model specs must list `associations`, `validations`, then `context \'scopes\'` before other sections.'
  MSG_SECTION_CONTEXT = 'Use `context \'%<name>s\'`, not `describe \'%<name>s\'`.'
  MSG_SCOPES_CONTEXT = 'Use `context \'scopes\'`, not `describe \'scopes\'` or `describe \'scope\'`.'
  MSG_MULTIPLE_SCOPES = 'Only one `context \'scopes\'` is allowed.'
  MSG_ASSOCIATION_CONTEXT = 'Association contexts must match `when belong_to`, `when have_many`, `when have_one`, or `when have_and_belong_to_many`.'
  MSG_SCOPE_AT_ROOT = 'Move `describe \'.%<name>s\'` into `context \'scopes\'`.'
  MSG_NOT_A_SCOPE = '`describe \'.%<name>s\'` inside `context \'scopes\'` must match a model `scope :%<name>s`.'

  ASSOCIATION_CONTEXT = /\Awhen (belong_to|have_many|have_one|have_one_attached|have_and_belong_to_many)\z/

  def on_block(node)
    return unless root_example_group?(node)

    sections = top_level_sections(node)
    check_section_order(sections)
    check_ordered_section_wrappers(sections)
    check_scopes_wrappers(sections)
    check_associations_contexts(sections)
    check_scope_examples(node, sections)
  end

  private

  def ordered_sections
    cop_config.fetch('OrderedSections', %w[associations validations scopes])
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

    %i[describe context].include?(send.method_name)
  end

  def section_label(node)
    send = node.send_node
    return unless send
    return unless %i[describe context].include?(send.method_name)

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

  # rubocop:disable-next Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/PerceivedComplexity
  def check_scopes_wrappers(sections)
    scope_sections = sections.select do |section|
      send = section.send_node
      name = send.arguments.first&.value&.to_s
      send.method_name == :describe && %w[scope scopes].include?(name)
    end

    scope_sections.each { |section| add_offense(section, message: MSG_SCOPES_CONTEXT) }

    contexts = sections.count do |section|
      section.send_node.method_name == :context && section.send_node.arguments.first&.value == 'scopes'
    end
    return if contexts <= 1

    sections.each do |section|
      next unless section.send_node.method_name == :context
      next unless section.send_node.arguments.first&.value == 'scopes'

      add_offense(section, message: MSG_MULTIPLE_SCOPES)
    end
  end

  # rubocop:disable-next Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity
  def check_associations_contexts(sections)
    associations = sections.find { |section| section_label(section) == 'associations' }
    return unless associations&.body

    associations.body.each_child_node do |child|
      next unless child.block_type? && child.send_node.method_name == :context

      name = child.send_node.arguments.first&.value&.to_s
      next if name&.match?(ASSOCIATION_CONTEXT)

      add_offense(child, message: MSG_ASSOCIATION_CONTEXT)
    end
  end

  # rubocop:disable-next Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/PerceivedComplexity
  def check_scope_examples(_node, sections)
    scopes_context = sections.find do |section|
      section.send_node.method_name == :context && section.send_node.arguments.first&.value == 'scopes'
    end
    declared = model_scope_names
    return if declared.empty?

    sections.each do |section|
      next unless section.send_node.method_name == :describe

      name = scope_method_name(section)
      next unless name
      next unless declared.include?(name)

      add_offense(section, message: format(MSG_SCOPE_AT_ROOT, name: name))
    end

    return unless scopes_context&.body

    scopes_context.body.each_child_node do |child|
      next unless child.block_type? && child.send_node.method_name == :describe

      name = scope_method_name(child)
      next unless name
      next if declared.include?(name)

      add_offense(child, message: format(MSG_NOT_A_SCOPE, name: name))
    end
  end

  def scope_method_name(node)
    argument = node.send_node.arguments.first
    return unless argument&.str_type?
    return unless argument.value.start_with?('.')

    argument.value.delete_prefix('.')
  end

  def model_scope_names
    path = model_path_for_spec
    return [] unless path && File.exist?(path)

    File.read(path).scan(/\bscope\s+:(\w+)\b/).flatten
  end

  def model_path_for_spec
    spec_path = processed_source.file_path
    return unless spec_path.include?('/spec/models/')

    basename = File.basename(spec_path, '_spec.rb')
    File.expand_path("app/models/#{basename}.rb", Dir.pwd)
  end
end
