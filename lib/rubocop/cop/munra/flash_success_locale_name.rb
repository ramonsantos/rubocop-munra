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
  # rubocop:disable-next Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/PerceivedComplexity
  def on_other_file
    section_key = locale_section_key
    entry_key = locale_entry_key
    interpolation = required_interpolation
    success_line = success_line_pattern(entry_key)
    in_section = false
    section_indent = nil

    processed_source.raw_source.each_line.with_index(1) do |line, line_number|
      indent = line[/^\s*/].length

      if line.match?(/^\s*#{Regexp.escape(section_key)}:\s*$/)
        in_section = true
        section_indent = indent
        next
      end

      in_section = false if in_section && indent <= section_indent && line.match?(/^\s*\S/)

      next unless in_section

      match = success_line.match(line)
      next unless match

      value = match[:quoted] || match[:bare]
      next if value.include?(interpolation)

      add_offense(line_range(line_number), message: format(MSG, interpolation: interpolation))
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
