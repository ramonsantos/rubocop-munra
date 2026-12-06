# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::LiteralExpectation do
  subject { inspect_cop(RuboCop::Cop::Munra::LiteralExpectation, source, filename, cop_config) }

  let(:format_cpf_message) { 'Use literal values in expectations instead of `format_cpf`.' }
  let(:format_phone_message) { 'Use literal values in expectations instead of `format_phone`.' }
  let(:i18n_message) { 'Use literal values in expectations instead of `I18n.t`.' }
  let(:filename) { 'spec/models/foo_spec.rb' }
  let(:cop_config) { {} }

  context 'when expect uses I18n.t' do
    let(:source) do
      <<~RUBY
        expect(I18n.t('foo.bar')).to eq('bar')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(i18n_message, subject.first.message)
    end
  end

  context 'when expect uses I18n.translate' do
    let(:source) do
      <<~RUBY
        expect(I18n.translate('foo.bar')).to eq('bar')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(i18n_message, subject.first.message)
    end
  end

  context 'when expect uses bare t' do
    let(:expected_message) { 'Use literal values in expectations instead of `t`.' }

    let(:source) do
      <<~RUBY
        expect(t('foo.bar')).to eq('bar')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(expected_message, subject.first.message)
    end
  end

  context 'when expect uses a forbidden formatter' do
    let(:source) do
      <<~RUBY
        expect(format_cpf(user.cpf)).to eq('123.456.789-00')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(format_cpf_message, subject.first.message)
    end
  end

  context 'when ForbiddenFormatters is overridden' do
    let(:cop_config) { { 'ForbiddenFormatters' => ['format_phone'] } }

    let(:source) do
      <<~RUBY
        expect(format_phone(user.phone)).to eq('(11) 99999-9999')
      RUBY
    end

    it 'registers an offense for the configured formatter' do
      assert_equal(1, subject.size)
      assert_equal(format_phone_message, subject.first.message)
    end
  end

  context 'when ForbiddenFormatters adds a formatter outside the defaults' do
    let(:cop_config) { { 'ForbiddenFormatters' => ['format_cnpj'] } }
    let(:format_cnpj_message) { 'Use literal values in expectations instead of `format_cnpj`.' }

    let(:source) do
      <<~RUBY
        expect(format_cnpj(user.cnpj)).to eq('12.345.678/0001-90')
      RUBY
    end

    it 'registers an offense for the extra formatter' do
      assert_equal(1, subject.size)
      assert_equal(format_cnpj_message, subject.first.message)
    end
  end

  context 'when expect uses a literal value' do
    let(:source) do
      <<~RUBY
        expect(user.name).to eq('Ada')
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when I18n.t is used outside expect' do
    let(:source) do
      <<~RUBY
        message = I18n.t('foo.bar')
        expect(message).to eq('bar')
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when expect is called on a receiver' do
    let(:source) do
      <<~RUBY
        RSpec.expect(I18n.t('foo.bar')).to eq('bar')
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when expect has no argument' do
    let(:source) do
      <<~RUBY
        expect.to eq(true)
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when inside_expect_block? sees expect without an argument' do
    subject { RuboCop::Cop::Munra::LiteralExpectation.new(RuboCop::Config.new({}, '/'), nil) }

    let(:expect_without_args) do
      RuboCop::ProcessedSource.new('expect().to eq(1)', 3.2).ast.each_node(:send).find do |node|
        node.method_name == :expect
      end
    end

    let(:nested_send) do
      parent = expect_without_args
      Class.new do
        define_method(:each_ancestor) do |type, &block|
          return enum_for(:each_ancestor, type) unless block

          block.call(parent) if type == :send
        end

        define_method(:source_range) do
          buffer = Parser::Source::Buffer.new('(test)', source: 'x')
          Parser::Source::Range.new(buffer, 0, 1)
        end
      end.new
    end

    it 'returns false' do
      assert_equal(false, subject.send(:inside_expect_block?, nested_send))
    end
  end

  context 'when a forbidden call appears only in the matcher' do
    let(:source) do
      <<~RUBY
        expect(user.name).to eq(I18n.t('foo.bar'))
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when I18n calls an allowed method' do
    let(:source) do
      <<~RUBY
        expect(I18n.locale).to eq(:en)
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when t is called on a receiver inside expect' do
    let(:source) do
      <<~RUBY
        expect(helper.t('foo.bar')).to eq('bar')
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when a non-forbidden formatter is used' do
    let(:source) do
      <<~RUBY
        expect(format_currency(amount)).to eq('$10')
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end
end
