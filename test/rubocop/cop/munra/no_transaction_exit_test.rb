# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoTransactionExit do
  subject do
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
      assert_equal(1, subject.size)
      assert_equal(
        format(RuboCop::Cop::Munra::NoTransactionExit::MSG, keyword: :return),
        subject.first.message
      )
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
      assert_equal(1, subject.size)
      assert_equal(
        format(RuboCop::Cop::Munra::NoTransactionExit::MSG, keyword: :next),
        subject.first.message
      )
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
      assert_empty(subject)
    end
  end
end
