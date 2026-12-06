# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoTransactionExit do
  let(:next_message) { 'Do not use `next` in a transaction block; use `raise ActiveRecord::Rollback` to abort.' }
  let(:return_message) { 'Do not use `return` in a transaction block; use `raise ActiveRecord::Rollback` to abort.' }

  let(:offenses) do
    inspect_cop(RuboCop::Cop::Munra::NoTransactionExit, source, 'app/models/foo.rb')
  end

  context 'when return is used inside a transaction block' do
    let(:source) do
      <<~RUBY
        ApplicationRecord.transaction do
          return false
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(return_message, offenses.first.message)
    end
  end

  context 'when next is used inside a with_lock block' do
    let(:source) do
      <<~RUBY
        record.with_lock do
          next if skip?
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(next_message, offenses.first.message)
    end
  end

  context 'when return is used inside with_lock on a local variable' do
    let(:source) do
      <<~RUBY
        user = find_user
        user.with_lock do
          return false
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(return_message, offenses.first.message)
    end
  end

  context 'when return is used inside with_lock on an ivar' do
    let(:source) do
      <<~RUBY
        @record.with_lock do
          return false
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(return_message, offenses.first.message)
    end
  end

  context 'when return is used inside a safe-navigation with_lock' do
    let(:source) do
      <<~RUBY
        user&.with_lock do
          return false
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(return_message, offenses.first.message)
    end
  end

  context 'when the transaction aborts with ActiveRecord::Rollback' do
    let(:source) do
      <<~RUBY
        ApplicationRecord.transaction do
          raise ActiveRecord::Rollback
        end

        record.with_lock do
          raise ActiveRecord::Rollback if skip?
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when next is outside a transaction' do
    let(:source) do
      <<~RUBY
        items.each do
          next if skip?
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when return is outside the transaction or nested in another block' do
    let(:source) do
      <<~RUBY
        def finish
          return false
        end
        ApplicationRecord.transaction do
          items.each { return false }
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end
end
