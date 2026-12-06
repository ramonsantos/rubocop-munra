# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::CustomValidator do
  subject { inspect_cop(RuboCop::Cop::Munra::CustomValidator, source, filename, cop_config) }

  let(:cop_config) { {} }
  let(:filename) { 'app/validators/foo_validator.rb' }

  context 'when a Validator inherits from EachValidator' do
    let(:source) do
      <<~RUBY
        class FooValidator < ActiveModel::EachValidator
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal('Custom validators must inherit from `ActiveModel::Validator`.', subject.first.message)
    end
  end

  context 'when a Validator inherits from ActiveModel::Validator and implements validate' do
    let(:source) do
      <<~RUBY
        class FooValidator < ActiveModel::Validator
          def validate(record)
          end
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when a Validator inherits from ActiveModel::Validator without validate' do
    let(:source) do
      <<~RUBY
        class FooValidator < ActiveModel::Validator
        end
      RUBY
    end

    it 'registers an offense for the missing method' do
      assert_equal(1, subject.size)
      assert_equal('Custom validators must implement `validate(record)`.', subject.first.message)
    end
  end

  context 'when a Validator inherits from another Validator subclass' do
    let(:source) do
      <<~RUBY
        class FooValidator < BaseValidator
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when a class does not end with Validator' do
    let(:source) do
      <<~RUBY
        class FooService < ActiveModel::EachValidator
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when a Validator has no superclass' do
    let(:source) do
      <<~RUBY
        class FooValidator
          def validate(record)
          end
        end
      RUBY
    end

    it 'registers an offense for the superclass' do
      assert_equal(1, subject.size)
      assert_equal('Custom validators must inherit from `ActiveModel::Validator`.', subject.first.message)
    end
  end

  context 'when a Validator inherits from a non-Validator constant' do
    let(:source) do
      <<~RUBY
        class FooValidator < Object
          def validate(record)
          end
        end
      RUBY
    end

    it 'registers an offense for the superclass' do
      assert_equal(1, subject.size)
      assert_equal('Custom validators must inherit from `ActiveModel::Validator`.', subject.first.message)
    end
  end

  context 'when a Validator inherits from a non-constant expression' do
    let(:source) do
      <<~RUBY
        class FooValidator < some_superclass
          def validate(record)
          end
        end
      RUBY
    end

    it 'registers an offense for the superclass' do
      assert_equal(1, subject.size)
      assert_equal('Custom validators must inherit from `ActiveModel::Validator`.', subject.first.message)
    end
  end

  context 'when RequiredSuperclass is overridden' do
    let(:cop_config) { { 'RequiredSuperclass' => 'Custom::Validator' } }
    let(:source) do
      <<~RUBY
        class FooValidator < Custom::Validator
          def validate(record)
          end
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when ForbiddenSuperclassPattern is overridden' do
    let(:cop_config) { { 'ForbiddenSuperclassPattern' => 'LegacyValidator' } }
    let(:source) do
      <<~RUBY
        class FooValidator < ActiveModel::LegacyValidator
          def validate(record)
          end
        end
      RUBY
    end

    it 'registers an offense for the forbidden superclass' do
      assert_equal(1, subject.size)
      assert_equal('Custom validators must inherit from `ActiveModel::Validator`.', subject.first.message)
    end
  end

  context 'when RequiredMethod is overridden' do
    let(:cop_config) { { 'RequiredMethod' => 'call' } }
    let(:source) do
      <<~RUBY
        class FooValidator < ActiveModel::Validator
          def call(record)
          end
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when a Validator inherits from a non-validator constant' do
    let(:source) do
      <<~RUBY
        class FooValidator < ApplicationRecord
          def validate(record)
          end
        end
      RUBY
    end

    it 'registers a superclass offense' do
      assert_equal(1, subject.size)
      assert_equal(
        format(
          RuboCop::Cop::Munra::CustomValidator::MSG_SUPER,
          superclass: 'ActiveModel::Validator'
        ),
        subject.first.message
      )
    end
  end
end
