# frozen_string_literal: true

# Named `subject` must be the first declaration in its example group;
# anonymous `subject` is not allowed; do not repeat the subject body
# inline inside `expect`.
#
# @example Subject must be named and first
#   # bad
#   RSpec.describe FooService do
#     let(:name) { 'x' }
#     subject(:result) { described_class.call(name:) }
#   end
#
#   # bad
#   RSpec.describe FooService do
#     subject { described_class.call }
#   end
#
#   # good
#   RSpec.describe FooService do
#     subject(:result) { described_class.call(name: 'x') }
#
#     let(:name) { 'x' }
#   end
#
# @example Do not repeat the subject body in expect
#   # bad
#   RSpec.describe FooService do
#     subject(:result) { described_class.call(name: 'x') }
#
#     it 'works' do
#       expect(described_class.call(name: 'x')).to be(true)
#     end
#   end
#
#   # good
#   RSpec.describe FooService do
#     subject(:result) { described_class.call(name: 'x') }
#
#     it 'works' do
#       expect(result).to be(true)
#     end
#   end
class RuboCop::Cop::Munra::NamedSubjectLayout < RuboCop::Cop::Base
  extend RuboCop::Cop::AutoCorrector
  include RuboCop::Cop::Munra::RSpecHelpers

  MSG_NAMED = 'Use a named `subject(:name)` instead of an anonymous `subject`.'
  MSG_FIRST = '`subject` must be the first declaration in the example group.'
  MSG_REPEAT = 'Use the named subject `%<name>s` in the expectation instead of repeating its body.'

  SUBJECT_METHODS = [:subject, :subject!].freeze

  def on_block(node)
    check_example_group(node) if example_group?(node)
    check_example_expects(node) if example?(node)
  end

  private

  def http_methods
    Array(cop_config.fetch('HttpMethods', ['get', 'post', 'put', 'patch', 'delete'])).map(&:to_sym)
  end

  def check_example_group(node)
    statements = block_statement_children(node)
    subject_nodes = statements.select { |statement| subject_declaration?(statement) }
    return if subject_nodes.empty?

    subject_nodes.each do |subject_node|
      add_offense(subject_node, message: MSG_NAMED) unless named_subject?(subject_node)
    end

    return if subject_declaration?(statements.first)

    add_offense(subject_nodes.first, message: MSG_FIRST)
  end

  def check_example_expects(node)
    subjects = ancestral_named_subjects(node)
    return if subjects.empty?

    each_expect_expression(node) do |expression|
      offense_repeated_subject(node, subjects, expression)
    end
  end

  # Multiple evaluations of the same call need the raw body (memoized subject would lie).
  def offense_repeated_subject(example_node, subjects, expression)
    matching = subjects.find { |subject_node| same_body?(subject_node, expression) }
    return unless matching

    body = subject_body_node(matching)
    return if body_occurrences_in_example(example_node, body) > 1

    name = subject_name(matching)
    add_offense(expression, message: format(MSG_REPEAT, name: name)) do |corrector|
      corrector.replace(expression, name.to_s)
    end
  end

  def body_occurrences_in_example(example_node, body_node)
    target = normalize(body_node.source)
    example_node.each_descendant(:send).count do |send_node|
      send_node == body_node || normalize(send_node.source) == target
    end
  end

  def subject_declaration?(node)
    return subject_send?(node) if node.send_type?
    return false unless node.block_type?

    subject_send?(node.send_node)
  end

  def subject_send?(node) = node.send_type? && node.receiver.nil? && SUBJECT_METHODS.include?(node.method_name)

  def named_subject?(node) = subject_send_node(node).first_argument&.sym_type?

  def subject_name(node) = subject_send_node(node).first_argument.value

  def subject_send_node(node) = (node.block_type? ? node.send_node : node)

  def subject_body_node(node) = (node.block_type? ? node.body : nil)

  def ancestral_named_subjects(node)
    subjects = []

    node.each_ancestor(:block) do |ancestor|
      next unless example_group?(ancestor)

      block_statement_children(ancestor).each do |statement|
        next unless subject_declaration?(statement) && named_subject?(statement)

        subjects << statement
      end
    end

    subjects
  end

  def each_expect_expression(example_node)
    example_node.each_descendant(:send) do |send_node|
      next unless send_node.method_name == :expect && send_node.receiver.nil?

      parent = send_node.parent
      if parent.is_a?(RuboCop::AST::BlockNode) && parent.send_node == send_node
        yield(parent.body) if parent.body
      elsif send_node.first_argument
        yield(send_node.first_argument)
      end
    end
  end

  def same_body?(subject_node, expression)
    body = subject_body_node(subject_node)
    return false unless body
    return false unless actionable_expression?(expression)

    body == expression || normalize(body.source) == normalize(expression.source)
  end

  def normalize(source) = source.gsub(/\s+/, ' ').strip

  def actionable_expression?(node)
    return false unless node.send_type?

    described_class_call?(node) || (node.receiver.nil? && http_methods.include?(node.method_name)) || (node.method_name == :call && node.receiver&.const_type?)
  end

  def described_class_call?(node)
    return true if node.method_name == :call && described_class_receiver?(node.receiver)

    [:perform_now, :perform_later].include?(node.method_name) && described_class_receiver?(node.receiver)
  end

  def described_class_receiver?(receiver)
    receiver&.send_type? && receiver.receiver.nil? && receiver.method_name == :described_class
  end
end
