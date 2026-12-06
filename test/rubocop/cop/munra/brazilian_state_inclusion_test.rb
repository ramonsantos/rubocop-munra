# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::BrazilianStateInclusion do
  subject { inspect_cop(RuboCop::Cop::Munra::BrazilianStateInclusion, source, filename, cop_config) }

  let(:cop_config) { {} }
  let(:expected_message) { '`address_state` must validate inclusion in `BrazilianState::CODES`.' }
  let(:filename) { 'app/models/foo.rb' }

  context 'when address_state lacks inclusion in BrazilianState::CODES' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :address_state, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(expected_message, subject.first.message)
    end
  end

  context 'when address_state includes BrazilianState::CODES' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :address_state, presence: true, inclusion: { in: BrazilianState::CODES }
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when validates targets a different attribute' do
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

  context 'when inclusion uses a different constant' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :address_state, inclusion: { in: Other::CODES }
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when inclusion value is not a hash' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :address_state, inclusion: BrazilianState::CODES
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when inclusion in uses a non-constant' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :address_state, inclusion: { in: %w[PE SP] }
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when a hash option other than inclusion is present' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :address_state, presence: true, allow_nil: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when Attribute and InclusionConstant are overridden' do
    let(:expected_message) { '`state` must validate inclusion in `State::ALL`.' }

    let(:cop_config) do
      {
        'Attribute' => 'state',
        'InclusionConstant' => 'State::ALL'
      }
    end

    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :state, presence: true
        end
      RUBY
    end

    it 'registers an offense for the configured attribute' do
      assert_equal(1, subject.size)
      assert_equal(expected_message, subject.first.message)
    end
  end

  context 'when overridden attribute includes the configured constant' do
    let(:cop_config) do
      {
        'Attribute' => 'state',
        'InclusionConstant' => 'State::ALL'
      }
    end

    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :state, inclusion: { in: State::ALL }
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end
end
