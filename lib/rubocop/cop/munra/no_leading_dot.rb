# frozen_string_literal: true

# Flags a method chain broken with a leading dot.
#
# @example
#   # bad
#   user
#     .name
#
#   # good
#   user.
#     name
class RuboCop::Cop::Munra::NoLeadingDot < RuboCop::Cop::Base
  extend RuboCop::Cop::AutoCorrector

  MSG = 'Do not break method chains with a leading dot on a new line.'

  def on_send(node)
    register_leading_dot(node)
  end

  def on_csend(node)
    register_leading_dot(node)
  end

  private

  def register_leading_dot(node)
    dot = node.loc.dot
    receiver = node.receiver
    return unless dot && receiver
    return unless dot.line > receiver.source_range.last_line

    add_offense(dot) do |corrector|
      corrector.remove(dot)
      corrector.insert_after(receiver, dot.source)
    end
  end
end
