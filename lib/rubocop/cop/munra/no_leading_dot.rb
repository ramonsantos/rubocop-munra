# frozen_string_literal: true

# Flags a chained call whose dot and method name are on different lines.
#
# The dot may sit at the end of the receiver line or at the start of the next
# line. Both are offenses. Breaking arguments across lines is fine when the
# dot stays on the same line as the method name.
#
# @example
#   # bad
#   articles.
#     includes(:author, category: [:parent]).
#     joins(:author, :category).
#     order("categories.name ASC, articles.title ASC")
#
#   # bad
#   articles
#     .includes(:author, category: [:parent])
#     .joins(:author, :category)
#
#   # good
#   articles.includes(
#     :author, category: [:parent]
#   ).joins(
#     :author, :category
#   ).order(
#     "categories.name ASC, articles.title ASC"
#   )
#
#   # good
#   articles.includes(:author, category: [:parent]).joins(:author, :category).order("categories.name ASC, articles.title ASC")
class RuboCop::Cop::Munra::NoLeadingDot < RuboCop::Cop::Base
  extend RuboCop::Cop::AutoCorrector

  MSG = 'Do not split a chained call so the dot and the method name are on different lines.'

  def on_send(node)
    register_split_dot(node)
  end

  def on_csend(node)
    register_split_dot(node)
  end

  private

  def register_split_dot(node)
    return unless split_call?(node)
    return add_offense(node.loc.dot) unless node.equal?(chain_root(node))

    corrected = joined_source(node)
    return add_offense(node.loc.dot) if corrected == node.source

    add_offense(node.loc.dot) do |corrector|
      corrector.replace(node.source_range, corrected)
    end
  end

  def split_call?(node)
    dot = node.loc.dot
    return false unless dot

    !dot_on_call_line?(dot, node.loc.selector, node.receiver)
  end

  def dot_on_call_line?(dot, selector, receiver)
    line = dot.line
    line == selector.line && line == receiver.source_range.last_line
  end

  def chain_root(node)
    return chain_root(node.parent) if chained_to_split_parent?(node)

    node
  end

  def chained_to_split_parent?(node)
    parent = node.parent
    return false unless parent
    return false unless parent.call_type?
    return false unless parent.receiver.equal?(node)

    split_call?(parent)
  end

  def joined_source(node)
    source = node.source.dup
    split_gaps(node).sort_by(&:begin_pos).reverse_each do |gap|
      next unless gap.source.match?(/\A\s*\z/)

      offset = node.source_range.begin_pos
      source[(gap.begin_pos - offset)...(gap.end_pos - offset)] = ''
    end
    source
  end

  def split_gaps(node)
    return [] unless split_call?(node)

    [split_range(node)] + split_gaps(node.receiver)
  end

  def split_range(node)
    dot = node.loc.dot
    selector = node.loc.selector
    start_pos, end_pos = if dot.line < selector.line
                           [dot.end_pos, selector.begin_pos]
                         else
                           [node.receiver.source_range.end_pos, dot.begin_pos]
                         end

    Parser::Source::Range.new(processed_source.buffer, start_pos, end_pos)
  end
end
