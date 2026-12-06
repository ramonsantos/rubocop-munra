# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoLeadingDot do
  let(:offense_message) { 'Do not break method chains with a leading dot on a new line.' }
  let(:offenses) { inspect_cop(RuboCop::Cop::Munra::NoLeadingDot, source) }

  context 'when a method chain breaks with a leading dot' do
    let(:source) do
      <<~RUBY
        foo
          .bar
      RUBY
    end

    it 'registers an offense and moves the trailing dot' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
      assert_equal("foo.\n  bar\n", offenses.first.corrector.rewrite)
    end
  end

  context 'when a safe-navigation chain breaks with a leading dot' do
    let(:source) do
      <<~RUBY
        foo
          &.bar
      RUBY
    end

    it 'registers an offense and preserves safe navigation' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
      assert_equal("foo&.\n  bar\n", offenses.first.corrector.rewrite)
    end
  end

  context 'when the chain uses a trailing dot' do
    let(:source) do
      <<~RUBY
        foo.
          bar
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when a multiline string contains a leading-dot-looking line' do
    let(:source) do
      <<~RUBY
        text = "
          .not_an_offense
        "
        foo.
          bar
      RUBY
    end

    it 'registers nothing for the string content' do
      assert_empty(offenses)
    end
  end

  context 'when a comment line looks like a leading dot' do
    let(:source) do
      <<~RUBY
        foo
          # .not_an_offense
          .bar
      RUBY
    end

    it 'registers only the real leading-dot offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end
end
