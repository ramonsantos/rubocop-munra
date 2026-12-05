# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoSpecMethod do
  subject do
    inspect_cop(RuboCop::Cop::Munra::NoSpecMethod, source, 'spec/models/foo_spec.rb')
  end

  let(:offense_message) { 'Do not define methods in spec files; use `let` and helpers.' }

  context 'when the spec defines an instance method' do
    let(:source) do
      <<~RUBY
        def helper
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(offense_message, subject.first.message)
    end
  end

  context 'when the spec defines a singleton method' do
    let(:source) do
      <<~RUBY
        def self.helper
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(offense_message, subject.first.message)
    end
  end

  context 'when the spec uses let' do
    let(:source) do
      <<~RUBY
        let(:user) { build_user }
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end
end
