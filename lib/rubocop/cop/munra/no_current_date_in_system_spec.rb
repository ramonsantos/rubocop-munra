# frozen_string_literal: true

# Disallow `Date.current` and `Date.today` in system specs.
#
# Prefer fixed dates so system specs stay deterministic.
#
# @example
#   # bad
#   fill_in 'Date', with: Date.current
#
#   # bad
#   fill_in 'Date', with: Date.today
#
#   # good
#   fill_in 'Date', with: Date.new(2024, 1, 15)
class RuboCop::Cop::Munra::NoCurrentDateInSystemSpec < RuboCop::Cop::Base
  MSG = 'Use fixed dates in system specs instead of `Date.current` / `Date.today`.'

  RESTRICT_ON_SEND = [:current, :today].freeze

  def on_send(node)
    return unless system_spec_file?
    return unless date_receiver?(node, :Date)

    add_offense(node)
  end

  private

  def system_spec_file?
    processed_source.file_path.to_s.match?(%r{(?:^|/)spec/system/})
  end

  def date_receiver?(node, name)
    node.receiver&.const_type? && node.receiver.short_name == name
  end
end
