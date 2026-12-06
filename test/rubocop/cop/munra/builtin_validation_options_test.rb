# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::BuiltinValidationOptions do
  subject { inspect_cop(RuboCop::Cop::Munra::BuiltinValidationOptions, source, filename) }

  let(:expected_message) { 'Use `validates_with` for custom validations instead of `validates :attr, %{key}: true`.' }
  let(:filename) { 'app/models/foo.rb' }

  context 'when validates uses a custom shorthand option' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :name, custom: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(expected_message, subject.first.message)
    end
  end

  context 'when validates uses only built-in options' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :name, presence: true, length: { maximum: 50 }
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when validates has no option hash' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :name
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when AllowedKeys is overridden' do
    subject do
      inspect_cop(
        RuboCop::Cop::Munra::BuiltinValidationOptions,
        source,
        filename,
        'AllowedKeys' => ['presence', 'custom']
      )
    end

    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :name, custom: true
        end
      RUBY
    end

    it 'does not register an offense for the allowed custom key' do
      assert_empty(subject)
    end
  end
end
