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
  MSG = 'Do not break method chains with a leading dot on a new line.'

  def on_new_investigation
    processed_source.lines.each_with_index do |line, index|
      next if line.strip.start_with?('#')
      next unless line.match?(/\A\s+\./)

      range = processed_source.buffer.line_range(index + 1)
      add_offense(range)
    end
  end
end
