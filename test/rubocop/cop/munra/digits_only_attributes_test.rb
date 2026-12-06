# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::DigitsOnlyAttributes do
  subject { inspect_cop(RuboCop::Cop::Munra::DigitsOnlyAttributes, source, filename, cop_config) }

  let(:cop_config) { {} }
  let(:filename) { 'app/models/foo.rb' }

  context 'when a model validates a digit attribute without the normalizer' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :cpf, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(
        'Include `normalizes_digits_only :cpf` when validating `:cpf`.',
        subject.first.message
      )
    end
  end

  context 'when a model validates a digit attribute with the normalizer' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :cpf, presence: true
          normalizes_digits_only :cpf
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when a model uses a manual before_validation normalize callback' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :cpf, presence: true
          before_validation :normalize_cpf
          normalizes_digits_only :cpf
        end
      RUBY
    end

    it 'registers an offense for the callback' do
      assert_equal(1, subject.size)
      assert_equal(
        'Use `normalizes_digits_only` for `:normalize_cpf` instead of manual callbacks.',
        subject.first.message
      )
    end
  end

  context 'when a model has no digit attribute validations' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :name, presence: true
          before_validation :normalize_name
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when validates uses a non-symbol digit attribute argument' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates 'cpf', presence: true
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when validates_with receives a digit attribute symbol' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates_with :cpf
        end
      RUBY
    end

    it 'registers a missing normalizer offense' do
      assert_equal(1, subject.size)
      assert_equal(
        'Include `normalizes_digits_only :cpf` when validating `:cpf`.',
        subject.first.message
      )
    end
  end

  context 'when before_validation has a non-symbol argument' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :phone, presence: true
          before_validation 'normalize_phone'
          normalizes_digits_only :phone
        end
      RUBY
    end

    it 'does not register a callback offense' do
      assert_empty(subject)
    end
  end

  context 'when before_validation uses an unmatched callback name' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :phone, presence: true
          before_validation :strip_phone
          normalizes_digits_only :phone
        end
      RUBY
    end

    it 'does not register a callback offense' do
      assert_empty(subject)
    end
  end

  context 'when the normalizer call includes a non-symbol argument' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :cpf, presence: true
          normalizes_digits_only 'cpf', :cpf
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when Attributes and NormalizerMethod are overridden' do
    let(:cop_config) do
      {
        'Attributes' => %w[tax_id],
        'NormalizerMethod' => 'normalize_digits'
      }
    end
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :tax_id, presence: true
        end
      RUBY
    end

    it 'registers an offense with the configured normalizer' do
      assert_equal(1, subject.size)
      assert_equal(
        'Include `normalize_digits :tax_id` when validating `:tax_id`.',
        subject.first.message
      )
    end
  end

  context 'when a model validates phone without the normalizer' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :phone, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(
        'Include `normalizes_digits_only :phone` when validating `:phone`.',
        subject.first.message
      )
    end
  end

  context 'when a model validates address_zip_code without the normalizer' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :address_zip_code, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(
        'Include `normalizes_digits_only :address_zip_code` when validating `:address_zip_code`.',
        subject.first.message
      )
    end
  end

  context 'when before_validation uses normalize_address_zip_code' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :address_zip_code, presence: true
          before_validation :normalize_address_zip_code
          normalizes_digits_only :address_zip_code
        end
      RUBY
    end

    it 'registers an offense for the configured attribute callback' do
      assert_equal(1, subject.size)
      assert_equal(
        'Use `normalizes_digits_only` for `:normalize_address_zip_code` instead of manual callbacks.',
        subject.first.message
      )
    end
  end

  context 'when Attributes override drives the manual callback pattern' do
    let(:cop_config) { { 'Attributes' => %w[tax_id] } }
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :tax_id, presence: true
          before_validation :normalize_tax_id
          before_validation :normalize_cpf
          normalizes_digits_only :tax_id
        end
      RUBY
    end

    it 'only flags normalize callbacks for configured attributes' do
      assert_equal(1, subject.size)
      assert_equal(
        'Use `normalizes_digits_only` for `:normalize_tax_id` instead of manual callbacks.',
        subject.first.message
      )
    end
  end

  context 'when validates and before_validation are called without arguments' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates
          validates :cpf, presence: true
          before_validation
          normalizes_digits_only :cpf
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end
end
