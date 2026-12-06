# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::FullErrorMessages do
  subject { inspect_cop(RuboCop::Cop::Munra::FullErrorMessages, source, filename) }

  let(:filename) { 'spec/models/foo_spec.rb' }

  context 'when errors are asserted with include' do
    let(:source) do
      <<~RUBY
        expect(record.errors[:name]).to include('is invalid')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(RuboCop::Cop::Munra::FullErrorMessages::MSG, subject.first.message)
    end
  end

  context 'when errors are asserted with eq' do
    let(:source) do
      <<~RUBY
        expect(record.errors[:name]).to eq(['is invalid'])
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when include is used without an errors accessor' do
    let(:source) do
      <<~RUBY
        expect(record.name).to include('invalid')
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when the expectation subject is not a send node' do
    let(:source) do
      <<~RUBY
        expect([:name]).to include('is invalid')
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when errors.to include is chained without expect' do
    let(:source) do
      <<~RUBY
        record.errors.to include('is invalid')
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when errors is asserted with include without brackets' do
    let(:source) do
      <<~RUBY
        expect(record.errors).to include('is invalid')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(RuboCop::Cop::Munra::FullErrorMessages::MSG, subject.first.message)
    end
  end

  context 'when errors.full_messages is asserted with include' do
    let(:source) do
      <<~RUBY
        expect(record.errors.full_messages).to include('is invalid')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(RuboCop::Cop::Munra::FullErrorMessages::MSG, subject.first.message)
    end
  end

  context 'when errors.messages is asserted with include' do
    let(:source) do
      <<~RUBY
        expect(record.errors.messages[:name]).to include('is invalid')
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(RuboCop::Cop::Munra::FullErrorMessages::MSG, subject.first.message)
    end
  end

  context 'when match_array is used for errors' do
    let(:source) do
      <<~RUBY
        expect(record.errors[:name]).to match_array(['is invalid'])
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when to is called with a nil receiver' do
    let(:source) { 'to include(1)' }

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when to is called without a matcher argument' do
    let(:source) { 'expect(record.errors).to' }

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when include has no arguments' do
    let(:source) do
      <<~RUBY
        expect(record.errors).to include()
      RUBY
    end

    it 'registers an offense without autocorrect payload' do
      assert_equal(1, subject.size)
    end
  end

  context 'when full_messages has no errors receiver' do
    let(:source) do
      <<~RUBY
        expect(full_messages).to include('is invalid')
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end
end
