# frozen_string_literal: true

# Expectations must use a literal, not a formatter, `I18n.t`, or `t`.
#
# Detects forbidden formatters (configurable) and i18n helpers inside
# `expect(...)` arguments so specs assert concrete values.
#
# @example
#   # bad
#   expect(I18n.t('foo.bar')).to eq('bar')
#
#   # bad
#   expect(t('foo.bar')).to eq('bar')
#
#   # bad
#   expect(format_cpf(user.cpf)).to eq('123.456.789-00')
#
#   # good
#   expect(user.cpf).to eq('123.456.789-00')
#
#   # good
#   expect(page).to have_content('Welcome')
class RuboCop::Cop::Munra::LiteralExpectation < RuboCop::Cop::Base
  MSG = 'Use literal values in expectations instead of `%<source>s`.'

  FORBIDDEN_SENDS = {
    t: 'I18n.t / t',
    translate: 'I18n.t / t'
  }.freeze
  RESTRICT_ON_SEND = [:t, :translate, :format_cpf, :format_phone, :format_cep].freeze

  def on_send(node)
    return unless inside_expect_block?(node)

    offense_for_formatter(node)
    offense_for_i18n(node)
  end

  private

  def forbidden_formatters
    cop_config.fetch('ForbiddenFormatters', ['format_cpf', 'format_phone', 'format_cep']).map(&:to_sym)
  end

  def inside_expect_block?(node)
    node.each_ancestor(:send).any? do |send|
      next false unless send.method_name == :expect && send.receiver.nil?

      argument = send.first_argument
      next false unless argument

      node.source_range.overlaps?(argument.source_range)
    end
  end

  def offense_for_formatter(node)
    return unless forbidden_formatters.include?(node.method_name)

    add_offense(node, message: format(MSG, source: node.method_name))
  end

  def offense_for_i18n(node)
    if node.receiver&.const_type? && node.receiver.short_name == :I18n && FORBIDDEN_SENDS.key?(node.method_name)
      add_offense(node, message: format(MSG, source: 'I18n.t'))
    elsif node.receiver.nil? && node.method_name == :t
      add_offense(node, message: format(MSG, source: 't'))
    end
  end
end
