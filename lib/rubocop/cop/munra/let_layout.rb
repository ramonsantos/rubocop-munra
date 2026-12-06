# frozen_string_literal: true

# Enforces blank lines and ordering for single-line versus multi-line `let` blocks.
#
# Single-line `let` declarations stay together without blank lines between them,
# and they come before multi-line `let` blocks. A multi-line `let` has a blank
# line before it (unless the previous line is empty or opens the surrounding
# block) and a blank line after it (unless the next line is blank or closes the
# surrounding block with `end`).
#
# @example Single-line lets stay together
#   # bad
#   RSpec.describe Foo do
#     let(:name) { 'Ada' }
#
#     let(:role) { 'admin' }
#   end
#
#   # good
#   RSpec.describe Foo do
#     let(:name) { 'Ada' }
#     let(:role) { 'admin' }
#   end
#
# @example Multi-line lets are padded
#   # bad
#   RSpec.describe Foo do
#     let(:name) { 'Ada' }
#     let(:profile) do
#       { role: 'admin' }
#     end
#   end
#
#   # good
#   RSpec.describe Foo do
#     let(:name) { 'Ada' }
#
#     let(:profile) do
#       { role: 'admin' }
#     end
#   end
#
# @example Single-line lets come before multi-line lets
#   # bad
#   RSpec.describe Foo do
#     let(:profile) do
#       { role: 'admin' }
#     end
#
#     let(:name) { 'Ada' }
#   end
#
#   # good
#   RSpec.describe Foo do
#     let(:name) { 'Ada' }
#
#     let(:profile) do
#       { role: 'admin' }
#     end
#   end
class RuboCop::Cop::Munra::LetLayout < RuboCop::Cop::Base
  include RuboCop::Cop::Munra::RSpecHelpers

  MSG_SINGLE_GAP = 'Do not add blank lines between single-line `let` declarations.'
  MSG_MULTILINE_LEADING = 'Add a blank line before multi-line `let` declarations.'
  MSG_MULTILINE_TRAILING = 'Add a blank line after multi-line `let` declarations.'
  MSG_SINGLE_BEFORE_MULTILINE = 'Single-line `let` declarations must come before multi-line `let` blocks.'

  def on_block(node)
    return unless example_group?(node)

    lets = let_declarations(node)
    return if lets.size < 2

    check_single_line_grouping(lets)
    check_single_before_multiline(lets)
  end

  private

  def let_declarations(node)
    return [] unless node.body

    block_statement_children(node).select { |child| let?(child) }
  end

  def single_line_let?(node)
    return false unless node.loc.begin && node.loc.end

    node.loc.begin.line == node.loc.end.line
  end

  def check_single_line_grouping(lets)
    lets.each_cons(2) do |left, right|
      next unless single_line_let?(left) && single_line_let?(right)
      next unless empty_line_between?(left, right)

      add_offense(right, message: MSG_SINGLE_GAP)
    end
  end

  def empty_line_between?(left, right)
    ((left.loc.end.line + 1)...right.loc.line).any? do |line_number|
      processed_source.lines[line_number - 1].strip.empty?
    end
  end

  def check_single_before_multiline(lets)
    seen_multiline = false
    lets.each do |let_node|
      if single_line_let?(let_node)
        add_offense(let_node, message: MSG_SINGLE_BEFORE_MULTILINE) if seen_multiline
      else
        seen_multiline = true
        check_multiline_padding(let_node)
      end
    end
  end

  def check_multiline_padding(let_node)
    return unless let_node.loc.begin && let_node.loc.end

    add_leading_multiline_padding_offense(let_node)
    add_trailing_multiline_padding_offense(let_node)
  end

  def add_leading_multiline_padding_offense(let_node)
    previous_line = let_node.loc.line - 1
    return unless previous_line.positive?
    return unless multiline_let_needs_leading_padding?(previous_line)

    add_offense(let_node, message: MSG_MULTILINE_LEADING)
  end

  def add_trailing_multiline_padding_offense(let_node)
    next_line = let_node.loc.end.line + 1
    return if next_line > processed_source.lines.length

    next_source = processed_source.lines[next_line - 1]
    return if next_source.strip.empty?
    return if block_closer_line?(next_source)

    add_offense(let_node, message: MSG_MULTILINE_TRAILING)
  end

  def block_closer_line?(line)
    ['end', '}'].include?(line.strip)
  end

  def multiline_let_needs_leading_padding?(previous_line)
    previous_source = processed_source.lines[previous_line - 1]
    return false if previous_source.strip.empty?
    return false if block_opener_line?(previous_source)

    true
  end

  def block_opener_line?(line)
    stripped = line.strip
    return true if stripped.end_with?('{')
    return true if stripped.match?(/\bdo(\s*\|.*\|)?\s*\z/)

    false
  end
end
