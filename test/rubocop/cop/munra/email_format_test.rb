# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::EmailFormat do
  subject { inspect_cop(RuboCop::Cop::Munra::EmailFormat, source, filename, cop_config) }

  let(:cop_config) { {} }
  let(:filename) { 'app/models/foo.rb' }

  let(:offense_message) do
    'Models with an email attribute need `validates_with EmailFormatValidator` (unless using Devise :validatable).'
  end

  context 'when a model validates email without EmailFormatValidator' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :email, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(offense_message, subject.first.message)
    end
  end

  context 'when a model validates email with EmailFormatValidator' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :email, presence: true
          validates_with EmailFormatValidator
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when a model uses Devise validatable' do
    let(:source) do
      <<~RUBY
        class User < ApplicationRecord
          devise :database_authenticatable, :validatable
          validates :email, presence: true
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when a model has no email validation' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :name, presence: true
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when validates uses a non-symbol email argument' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates 'email', presence: true
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when devise is present without validatable' do
    let(:source) do
      <<~RUBY
        class User < ApplicationRecord
          devise :database_authenticatable
          validates :email, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when devise uses a non-symbol argument' do
    let(:source) do
      <<~RUBY
        class User < ApplicationRecord
          devise 'validatable'
          validates :email, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when validates_with uses a different validator' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :email, presence: true
          validates_with OtherValidator
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when validates_with uses a non-constant argument' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :email, presence: true
          validates_with some_validator
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when Attribute is overridden' do
    let(:cop_config) { { 'Attribute' => 'mail' } }

    let(:offense_message) do
      'Models with an mail attribute need `validates_with EmailFormatValidator` (unless using Devise :validatable).'
    end

    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :mail, presence: true
        end
      RUBY
    end

    it 'registers an offense for the configured attribute' do
      assert_equal(1, subject.size)
      assert_equal(offense_message, subject.first.message)
    end
  end

  context 'when Validator is overridden' do
    let(:cop_config) { { 'Validator' => 'CustomEmailValidator' } }

    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :email, presence: true
          validates_with CustomEmailValidator
        end
      RUBY
    end

    it 'accepts the configured validator' do
      assert_empty(subject)
    end
  end

  context 'when DeviseSkipModule is overridden' do
    let(:cop_config) { { 'DeviseSkipModule' => 'custom_validatable' } }

    let(:source) do
      <<~RUBY
        class User < ApplicationRecord
          devise :custom_validatable
          validates :email, presence: true
        end
      RUBY
    end

    it 'skips the offense for the configured module' do
      assert_empty(subject)
    end
  end
end
