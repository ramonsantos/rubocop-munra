# frozen_string_literal: true

# Controller flash success locale strings must include the configured interpolation.
#
# Uses a line-oriented YAML scan. Folded/literal multiline scalars, anchors, and
# other complex YAML shapes may not be detected; keep success entries as plain
# quoted scalars when possible.
#
# @example
#   # bad
#   # config/locales/pt-BR.yml
#   pt-BR:
#     controllers:
#       employees:
#         create:
#           success: "Funcionário criado com sucesso."
#
# @example
#   # good
#   # config/locales/pt-BR.yml
#   pt-BR:
#     controllers:
#       employees:
#         create:
#           success: "Funcionário %{name} criado com sucesso."
class RuboCop::Cop::Munra::FlashSuccessLocaleName < RuboCop::Cop::Base
  MSG = 'Controller flash success messages must include `%<interpolation>s`.'

  # YAML locales are not valid Ruby — use `on_other_file`.
  def on_other_file
    state = { in_section: false, section_indent: nil }
    pattern = success_line_pattern(locale_entry_key)
    interpolation = required_interpolation

    processed_source.raw_source.each_line.with_index(1) do |line, line_number|
      update_section_state(state, line)
      next unless state[:in_section]

      check_success_line(line, line_number, pattern, interpolation)
    end
  end

  private

  def locale_section_key
    cop_config.fetch('SectionKey', 'controllers')
  end

  def locale_entry_key
    cop_config.fetch('EntryKey', 'success')
  end

  def required_interpolation
    # rubocop:disable-next Style/FormatStringToken -- I18n interpolation token, not Kernel#format
    cop_config.fetch('RequiredInterpolation', '%{name}')
  end

  def update_section_state(state, line)
    indent = line[/^\s*/].length

    if line.match?(/^\s*#{Regexp.escape(locale_section_key)}:\s*$/)
      state[:in_section] = true
      state[:section_indent] = indent
      return
    end

    return unless state[:in_section]
    return unless indent <= state[:section_indent] && line.match?(/^\s*\S/)

    state[:in_section] = false
  end

  def check_success_line(line, line_number, pattern, interpolation)
    match = pattern.match(line)
    return unless match

    value = match[:quoted] || match[:bare]
    return if value.include?(interpolation)

    add_offense(line_range(line_number), message: format(MSG, interpolation: interpolation))
  end

  def success_line_pattern(entry_key)
    /
      ^(?<indent>\s*)#{Regexp.escape(entry_key)}:\s*
      (?:
        ['"](?<quoted>.*)['"]
        |(?<bare>\S.*)
      )
      \s*$
    /x
  end

  def line_range(line_number)
    processed_source.buffer.line_range(line_number)
  end
end
