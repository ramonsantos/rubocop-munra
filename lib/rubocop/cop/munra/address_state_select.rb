# frozen_string_literal: true

# State fields must use a select backed by the configured options call, never free text.
#
# @example
#   # bad
#   <%= form.text_field :address_state %>
#
# @example
#   # bad
#   <%= form.select :address_state, [['PE', 'PE']] %>
#
# @example
#   # good
#   <%= form.select :address_state, BrazilianState.options_for_select %>
class RuboCop::Cop::Munra::AddressStateSelect < RuboCop::Cop::Base
  MSG_TEXT = 'Do not use a text field for `:%<attribute>s`; use a select with `%<options_call>s`.'
  MSG_OPTIONS = '`:%<attribute>s` select must use `%<options_call>s`.'

  # ERB is not valid Ruby — Commissioner calls `on_other_file` instead of `on_new_investigation`.
  def on_other_file
    source = processed_source.raw_source

    each_match_range(source, text_field_pattern) do |range|
      add_offense(range, message: text_offense_message)
    end

    each_match_range(source, select_pattern) do |range|
      segment = select_segment(source, range.begin_pos)
      next if segment.match?(options_pattern)

      add_offense(range, message: options_offense_message)
    end
  end

  private

  def state_attribute
    cop_config.fetch('Attribute', 'address_state')
  end

  def options_call
    cop_config.fetch('OptionsCall', 'BrazilianState.options_for_select')
  end

  def attribute_pattern
    Regexp.escape(state_attribute)
  end

  def text_field_pattern
    attr = attribute_pattern
    @text_field_pattern ||= /
      (?:
        (?<![A-Za-z0-9_])(?:text_field|text_field_tag|telephone_field|telephone_field_tag)\s*\(?\s*:#{attr}\b
        |attribute:\s*:#{attr}\b
      )
    /x
  end

  def select_pattern
    attr = attribute_pattern
    @select_pattern ||= /
      (?:
        \.select\s*\(?\s*:#{attr}\b
        |(?<![A-Za-z0-9_])select_tag\s*\(?\s*:#{attr}\b
        |(?<![A-Za-z0-9_])select\s*\(?\s*:#{attr}\b
      )
    /x
  end

  def options_pattern
    @options_pattern ||= Regexp.new("#{Regexp.escape(options_call)}\\b")
  end

  def message_interpolations
    { attribute: state_attribute, options_call: options_call }
  end

  def text_offense_message
    format(MSG_TEXT, **message_interpolations)
  end

  def options_offense_message
    format(MSG_OPTIONS, **message_interpolations)
  end

  def each_match_range(source, pattern)
    source.to_enum(:scan, pattern).each do
      match = Regexp.last_match
      yield(Parser::Source::Range.new(processed_source.buffer, match.begin(0), match.end(0)))
    end
  end

  # Limits the options check to the surrounding ERB tag or line so a good
  # select elsewhere in the file does not waive a bad one.
  def select_segment(source, begin_pos)
    close = source.index('%>', begin_pos)
    end_pos = close.nil? ? source.length : close
    source[begin_pos...end_pos]
  end
end
