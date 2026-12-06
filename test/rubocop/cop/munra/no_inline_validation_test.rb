# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoInlineValidation do
  let(:expected_message) { 'Use a validator class with `validates_with` instead of `validate`.' }
  let(:filename) { 'app/models/foo.rb' }

  let(:offenses) do
    inspect_cop(RuboCop::Cop::Munra::NoInlineValidation, source, filename)
  end

  context 'when validate is called without a receiver' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validate :check_foo
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(expected_message, offenses.first.message)
    end
  end

  context 'when validate is called on a receiver' do
    let(:source) { 'record.validate' }

    it 'does not register an offense' do
      assert_empty(offenses)
    end
  end

  context 'when validates_with is used instead' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates_with FooValidator
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(offenses)
    end
  end
end
