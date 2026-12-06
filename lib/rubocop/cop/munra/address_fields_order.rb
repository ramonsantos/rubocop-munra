# frozen_string_literal: true

# Address fields in views must follow the configured field order.
#
# @example
#   # bad
#   <%= form.select :address_state, BrazilianState.options_for_select %>
#   <%= render 'shared/icon_text_field', attribute: :address_zip_code %>
#   <%= render 'shared/icon_text_field', attribute: :address_city %>
#
# @example
#   # good
#   <%= render 'shared/icon_text_field', attribute: :address_zip_code %>
#   <%= form.select :address_state, BrazilianState.options_for_select %>
#   <%= render 'shared/icon_text_field', attribute: :address_city %>
class RuboCop::Cop::Munra::AddressFieldsOrder < RuboCop::Cop::Base
  MSG = 'Address fields must appear in order: %<fields>s.'

  # ERB is not valid Ruby — Commissioner calls `on_other_file` instead of `on_new_investigation`.
  def on_other_file
    positions = field_positions
    return if positions.size < 2

    fields = ordered_fields
    expected = fields.select { |field| positions.key?(field) }
    actual = positions.sort_by { |_field, index| index }.map(&:first)
    return if actual == expected

    add_offense(source_range(0, processed_source.raw_source.length), message: offense_message)
  end

  private

  def ordered_fields
    cop_config.fetch(
      'OrderedFields',
      ['address_zip_code', 'address_state', 'address_city', 'address_district', 'address_street', 'address_number', 'address_complement']
    ).map(&:to_sym)
  end

  def field_pattern
    fields = ordered_fields
    @field_pattern ||= /:(#{fields.map { |field| Regexp.escape(field.to_s) }.join('|')})\b/
  end

  def offense_message
    fields = ordered_fields.map { |field| field.to_s.delete_prefix('address_') }.join(', ')
    format(MSG, fields: fields)
  end

  def field_positions
    positions = {}

    processed_source.raw_source.to_enum(:scan, field_pattern).each do
      match = Regexp.last_match
      field = match[1].to_sym
      positions[field] ||= match.begin(0)
    end

    positions
  end

  def source_range(begin_pos, end_pos)
    Parser::Source::Range.new(processed_source.buffer, begin_pos, end_pos)
  end
end
