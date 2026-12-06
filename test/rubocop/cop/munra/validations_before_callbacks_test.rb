# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::ValidationsBeforeCallbacks do
  let(:filename) { 'app/models/foo.rb' }
  let(:offense_message) { 'Declare `validates` / `validates_with` before ActiveRecord callbacks.' }
  let(:offenses) do
    inspect_cop(RuboCop::Cop::Munra::ValidationsBeforeCallbacks, source, filename)
  end

  context 'when validates appears after a callback macro' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          before_validation :strip_name
          validates :name, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when validates_with appears after a callback macro' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          after_save :notify
          validates_with FooValidator
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when validates appears after a callback block' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          before_create do
            normalize
          end
          validates :name, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when validates appears after an around callback' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          around_save :with_lock
          validates :name, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when validates appears after after_commit variants' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          after_create_commit :notify
          validates :name, presence: true
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when validates appears before callbacks' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          validates :name, presence: true
          validates_with FooValidator
          before_validation :strip_name
          after_save :notify
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(offenses)
    end
  end

  context 'when a non-callback block precedes validates' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          scope :active do
            where(active: true)
          end
          validates :name, presence: true
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(offenses)
    end
  end

  context 'when the class body has methods and other sends' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
          attr_accessor :name

          def strip_name
            self.name = name.strip
          end

          validates :name, presence: true
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(offenses)
    end
  end

  context 'when the class body is empty' do
    let(:source) do
      <<~RUBY
        class Foo < ApplicationRecord
        end
      RUBY
    end

    it 'does not register an offense' do
      assert_empty(offenses)
    end
  end
end
