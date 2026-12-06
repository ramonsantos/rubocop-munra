# frozen_string_literal: true

# Section and scope-example checks shared by ModelSpecStructure.
#
# Not a cop. Expects the including class to define offense messages and
# `model_scope_names` / `section_label` / `scopes_context?` / `scope_method_name`.
module RuboCop::Cop::Munra::ModelSpecSectionChecks
  ASSOCIATION_CONTEXT = /\Awhen (belong_to|have_many|have_one|have_one_attached|have_and_belong_to_many)\z/

  private

  def check_associations_contexts(sections)
    associations = sections.find { |section| section_label(section) == 'associations' }
    return unless associations&.body

    each_association_context(associations.body) do |child, name|
      next if name&.match?(ASSOCIATION_CONTEXT)

      add_offense(child, message: self.class::MSG_ASSOCIATION_CONTEXT)
    end
  end

  def each_association_context(body)
    body.each_child_node do |child|
      next unless child.block_type? && child.send_node.method_name == :context

      yield(child, child.send_node.arguments.first&.value&.to_s)
    end
  end

  def check_scope_examples(sections)
    declared = model_scope_names
    return if declared.empty?

    flag_root_scope_examples(sections, declared)
    flag_unknown_scope_examples(sections, declared)
  end

  def flag_root_scope_examples(sections, declared)
    sections.each do |section|
      next unless section.send_node.method_name == :describe

      name = scope_method_name(section)
      next unless name && declared.include?(name)

      add_offense(section, message: format(self.class::MSG_SCOPE_AT_ROOT, name: name))
    end
  end

  def flag_unknown_scope_examples(sections, declared)
    scopes_context = sections.find { |section| scopes_context?(section) }
    return unless scopes_context&.body

    each_scope_describe(scopes_context.body) do |child, name|
      next if declared.include?(name)

      add_offense(child, message: format(self.class::MSG_NOT_A_SCOPE, name: name))
    end
  end

  def each_scope_describe(body)
    body.each_child_node do |child|
      next unless child.block_type? && child.send_node.method_name == :describe

      name = scope_method_name(child)
      next unless name

      yield(child, name)
    end
  end
end
