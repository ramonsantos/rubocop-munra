# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoCurrentDateInSystemSpec do
  let(:filename) { 'spec/system/foo_spec.rb' }
  let(:offense_message) { 'Use fixed dates in system specs instead of `Date.current` / `Date.today`.' }

  let(:offenses) do
    inspect_cop(RuboCop::Cop::Munra::NoCurrentDateInSystemSpec, source, filename)
  end

  context 'when Date.current is used' do
    let(:source) { "fill_in 'Date', with: Date.current" }

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when Date.today is used' do
    let(:source) { "fill_in 'Date', with: Date.today" }

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a fixed Date is used' do
    let(:source) { "fill_in 'Date', with: Date.new(2024, 1, 15)" }

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when Time.current is used' do
    let(:source) { 'Time.current' }

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when current is called without a receiver' do
    let(:source) { 'current' }

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when current is called on a non-constant receiver' do
    let(:source) { 'helper.current' }

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when Date.current is used outside a system spec' do
    let(:filename) { 'app/models/foo.rb' }
    let(:source) { 'Date.current' }

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when Date.current is used in a model spec' do
    let(:filename) { 'spec/models/foo_spec.rb' }
    let(:source) { 'Date.current' }

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end
end
