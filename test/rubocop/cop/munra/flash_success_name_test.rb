# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::FlashSuccessName do
  subject { inspect_cop(cop_class, source, filename, cop_config) }

  let(:cop_class) { RuboCop::Cop::Munra::FlashSuccessName }
  let(:name_key_message) { 'Flash success messages must include `name:` in the `I18n.t` / `t` call.' }
  let(:title_key_message) { 'Flash success messages must include `title:` in the `I18n.t` / `t` call.' }
  let(:filename) { 'app/controllers/foo_controller.rb' }
  let(:cop_config) { {} }

  context 'when a flash notice t call omits the interpolation key' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: t('messages.success')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(name_key_message, subject.first.message)
    end
  end

  context 'when a flash notice t call includes name:' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: t('messages.success', name: record.name)
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when a flash notice I18n.t call omits the interpolation key' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: I18n.t('messages.success')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when a flash notice translate call omits the interpolation key' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: translate('messages.success')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when a flash notice I18n.translate call omits the interpolation key' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: I18n.translate('messages.success')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when a flash notice hash argument omits the symbol key' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: t('messages.success', 'name' => record.name)
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when the locale key does not include the success fragment' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: t('messages.created')
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when the t call is not inside a notice pair' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, alert: t('messages.success')
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when the ancestor pair key is not a symbol' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, 'notice' => t('messages.success')
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when the first argument is not a string' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: t(:success)
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when the first argument is missing' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: t()
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when the receiver is a non-I18n constant' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: Helpers.t('messages.success')
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when the receiver is not a constant' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: i18n.t('messages.success')
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when I18n is called with an unrelated method' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: I18n.locale
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when a bare method is not t or translate' do
    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: flash_message('messages.success')
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when RequiredInterpolationKey is overridden' do
    let(:cop_config) { { 'RequiredInterpolationKey' => 'title' } }

    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: t('messages.success', title: record.name)
      RUBY
    end

    it 'registers no offense when the overridden key is present' do
      assert_empty(subject)
    end
  end

  context 'when RequiredInterpolationKey is overridden and missing' do
    let(:cop_config) { { 'RequiredInterpolationKey' => 'title' } }

    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: t('messages.success', name: record.name)
      RUBY
    end

    it 'registers an offense mentioning the overridden key' do
      assert_equal(1, subject.size)
      assert_equal(title_key_message, subject.first.message)
    end
  end

  context 'when LocaleKeyFragment is overridden' do
    let(:cop_config) { { 'LocaleKeyFragment' => 'ok' } }

    let(:source) do
      <<~RUBY
        redirect_to root_path, notice: t('messages.ok')
      RUBY
    end

    it 'registers an offense for the overridden fragment' do
      assert_equal(1, subject.size)
    end
  end
end
