# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoLeadingDot do
  subject { inspect_cop(RuboCop::Cop::Munra::NoLeadingDot, source) }

  context 'when a method chain breaks with a leading dot' do
    let(:source) do
      <<~RUBY
        foo
          .bar
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(RuboCop::Cop::Munra::NoLeadingDot::MSG, subject.first.message)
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
      assert_equal(1, subject.size)
    end
  end
end
