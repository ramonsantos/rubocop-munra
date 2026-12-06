# frozen_string_literal: true

# A success flash `t` / `I18n.t` call must pass the configured interpolation key.
#
# Only `notice:` keyword pairs are in scope (for example
# `redirect_to path, notice: t(...)`). Assignments such as
# `flash[:notice] = t(...)`, `flash.now[:notice]`, and `alert:` are out of scope.
#
# @example
#   # bad
#   redirect_to root_path, notice: t('messages.success')
#
# @example
#   # good
#   redirect_to root_path, notice: t('messages.success', name: record.name)
class RuboCop::Cop::Munra::FlashSuccessName < RuboCop::Cop::Base
  MSG = 'Flash success messages must include `%<key>s:` in the `I18n.t` / `t` call.'

  I18N_METHODS = %i[t translate].freeze
  RESTRICT_ON_SEND = I18N_METHODS

  def on_send(node)
    return unless i18n_success_without_name?(node)
    return unless flash_notice_context?(node)

    add_offense(node, message: format(MSG, key: required_interpolation_key))
  end

  private

  def required_interpolation_key
    cop_config.fetch('RequiredInterpolationKey', 'name').to_sym
  end

  def locale_key_fragment
    cop_config.fetch('LocaleKeyFragment', 'success')
  end

  # rubocop:disable-next Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity
  def i18n_success_without_name?(node)
    return false unless i18n_call?(node)

    key = node.first_argument
    return false unless key&.str_type?
    return false unless key.value.include?(locale_key_fragment)

    interpolation_key = required_interpolation_key
    hash = node.arguments.find(&:hash_type?)
    hash.nil? || hash.pairs.none? { |pair| pair.key.sym_type? && pair.key.value == interpolation_key }
  end

  def i18n_call?(node)
    return I18N_METHODS.include?(node.method_name) if node.receiver.nil?

    node.receiver.const_type? &&
      node.receiver.short_name == :I18n &&
      I18N_METHODS.include?(node.method_name)
  end

  def flash_notice_context?(node)
    node.each_ancestor(:pair).any? do |pair|
      pair.key.sym_type? && pair.key.value == :notice
    end
  end
end
