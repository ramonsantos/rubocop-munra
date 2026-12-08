# frozen_string_literal: true

# Flags a compound boolean whose operator sits on a different line from an operand.
#
# Hanging operands on following lines are offenses. Multiline method calls are fine
# when the `&&` or `||` stays on the same line as both operand edges.
#
# @example
#   # bad
#   def unpublished?
#     article.respond_to?(:published?) &&
#       !article.published? &&
#       (!article.respond_to?(:archived?) || !article.archived?)
#   end
#
#   # good
#   def unpublished?
#     article.respond_to?(:published?) && !article.published? && (!article.respond_to?(:archived?) || !article.archived?)
#   end
#
#   # good
#   article.categories.where(
#     published: true
#   ) && article.visible?
class RuboCop::Cop::Munra::SingleLineBoolean < RuboCop::Cop::Base
  extend RuboCop::Cop::AutoCorrector

  MSG = 'Keep a boolean expression on a single line.'

  def on_and(node)
    register_split_boolean(node)
  end

  def on_or(node)
    register_split_boolean(node)
  end

  private

  def register_split_boolean(node)
    return unless split_boolean?(node)
    return add_offense(node.loc.operator) unless node.equal?(boolean_root(node))

    corrected = joined_source(node)
    return add_offense(node.loc.operator) if corrected == node.source

    add_offense(node.loc.operator) do |corrector|
      corrector.replace(node.source_range, corrected)
    end
  end

  def split_boolean?(node)
    op_line = node.loc.operator.line
    lhs_mismatch = node.lhs.source_range.last_line != op_line
    rhs_mismatch = node.rhs.source_range.line != op_line
    lhs_mismatch | rhs_mismatch
  end

  def boolean_node?(node)
    node.and_type? || node.or_type?
  end

  def boolean_root(node)
    parent = node.parent
    child_match = boolean_child_of?(node, parent)
    parent_split = split_boolean?(parent) if child_match
    return boolean_root(parent) if child_match && parent_split

    node
  end

  def boolean_child_of?(node, parent)
    return false unless parent
    return false unless boolean_node?(parent)

    lhs_match = parent.lhs.equal?(node)
    rhs_match = parent.rhs.equal?(node)
    lhs_match | rhs_match
  end

  def joined_source(node)
    source = node.source.dup
    boolean_gaps(node).sort_by(&:begin_pos).reverse_each do |gap|
      next unless gap.source.match?(/\A(?:\s|\\)*\z/)

      offset = node.source_range.begin_pos
      source[(gap.begin_pos - offset)...(gap.end_pos - offset)] = ' '
    end
    source
  end

  def boolean_gaps(node)
    return [] unless split_boolean?(node)

    gaps = []
    gaps.concat(gaps_around_operator(node))
    gaps.concat(boolean_gaps_in(node.lhs))
    gaps.concat(boolean_gaps_in(node.rhs))
    gaps
  end

  def gaps_around_operator(node)
    gaps = []
    lhs_gap = lhs_operator_gap(node)
    gaps << lhs_gap if lhs_gap
    rhs_gap = operator_rhs_gap(node)
    gaps << rhs_gap if rhs_gap
    gaps
  end

  def boolean_gaps_in(child)
    return boolean_gaps(child) if boolean_node?(child)

    []
  end

  def lhs_operator_gap(node)
    operator = node.loc.operator
    return nil if node.lhs.source_range.last_line == operator.line

    range_between(node.lhs.source_range.end_pos, operator.begin_pos)
  end

  def operator_rhs_gap(node)
    operator = node.loc.operator
    return nil if node.rhs.source_range.line == operator.line

    range_between(operator.end_pos, node.rhs.source_range.begin_pos)
  end

  def range_between(start_pos, end_pos)
    Parser::Source::Range.new(processed_source.buffer, start_pos, end_pos)
  end
end
