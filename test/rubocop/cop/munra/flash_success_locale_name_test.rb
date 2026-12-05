# frozen_string_literal: true

require 'test_helper'

# rubocop:disable-next Style/FormatStringToken -- asserts and fixtures use I18n `%{name}` tokens
describe RuboCop::Cop::Munra::FlashSuccessLocaleName do
  subject { inspect_cop(cop_class, source, filename, cop_config) }

  let(:cop_class) { RuboCop::Cop::Munra::FlashSuccessLocaleName }
  let(:filename) { 'config/locales/pt-BR.yml' }
  let(:cop_config) { {} }

  context 'when a controllers success entry omits the interpolation' do
    let(:source) do
      <<~YAML
        pt-BR:
          controllers:
            employees:
              create:
                success: "Funcionário criado com sucesso."
      YAML
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(
        'Controller flash success messages must include `%{name}`.',
        subject.first.message
      )
    end
  end

  context 'when a controllers success entry includes the interpolation' do
    let(:source) do
      <<~YAML
        pt-BR:
          controllers:
            employees:
              create:
                success: "Funcionário %{name} criado com sucesso."
      YAML
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when a bare success value omits the interpolation' do
    let(:source) do
      <<~YAML
        pt-BR:
          controllers:
            employees:
              create:
                success: Created successfully.
      YAML
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when success appears outside the controllers section' do
    let(:source) do
      <<~YAML
        pt-BR:
          models:
            employee:
              success: "Created."
          controllers:
            employees:
              create:
                success: "Funcionário %{name} criado."
      YAML
    end

    it 'registers no offense for the models entry' do
      assert_empty(subject)
    end
  end

  context 'when the controllers section ends before a later success key' do
    let(:source) do
      <<~YAML
        pt-BR:
          controllers:
            employees:
              create:
                success: "Funcionário %{name} criado."
          other:
            success: "Outside section."
      YAML
    end

    it 'registers no offense for the later success key' do
      assert_empty(subject)
    end
  end

  context 'when blank lines appear inside the controllers section' do
    let(:source) do
      <<~YAML
        pt-BR:
          controllers:
            employees:
              create:

                success: "Missing interpolation."
      YAML
    end

    it 'still registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when RequiredInterpolation is overridden' do
    let(:cop_config) { { 'RequiredInterpolation' => '%{title}' } }
    let(:source) do
      <<~YAML
        pt-BR:
          controllers:
            posts:
              create:
                success: "Post %{name} created."
      YAML
    end

    it 'registers an offense for the configured interpolation' do
      assert_equal(1, subject.size)
      assert_equal(
        'Controller flash success messages must include `%{title}`.',
        subject.first.message
      )
    end
  end

  context 'when SectionKey and EntryKey are overridden' do
    let(:cop_config) do
      {
        'EntryKey' => 'notice',
        'SectionKey' => 'flash'
      }
    end
    let(:source) do
      <<~YAML
        pt-BR:
          flash:
            create:
              notice: "Done."
          controllers:
            create:
              success: "Also done."
      YAML
    end

    it 'registers an offense only under the configured keys' do
      assert_equal(1, subject.size)
      assert_equal(
        'Controller flash success messages must include `%{name}`.',
        subject.first.message
      )
    end
  end

  context 'when there is no matching section' do
    let(:source) do
      <<~YAML
        pt-BR:
          models:
            employee:
              create:
                success: "Created."
      YAML
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end
end
