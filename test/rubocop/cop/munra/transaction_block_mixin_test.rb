# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::TransactionBlockMixin do
  subject do
    Class.new do
      include(RuboCop::Cop::Munra::TransactionBlockMixin)

      public(
        :transaction_block?,
        :transaction_receiver?,
        :direct_transaction_block_for,
        :exit_in_direct_transaction_body?
      )
    end.new
  end

  let(:block_without_send) do
    RuboCop::AST::BlockNode.new(
      :block,
      [nil, RuboCop::AST::Node.new(:args, []), nil]
    )
  end

  def block_of(source)
    node = parse_source(source)
    node.block_type? ? node : node.each_node(:block).first
  end

  def find_node(source, type)
    parse_source(source).each_node(type).first
  end

  describe '#transaction_block?' do
    it 'accepts transaction and with_lock' do
      assert(subject.transaction_block?(block_of('transaction { 1 }')))
      assert(subject.transaction_block?(block_of('record.with_lock { 1 }')))
      assert(subject.transaction_block?(block_of('ApplicationRecord.transaction { 1 }')))
    end

    it 'rejects a plain call, a literal receiver, and a block without a send' do
      refute(subject.transaction_block?(block_of('save { 1 }')))
      refute(subject.transaction_block?(block_of('1.transaction { 1 }')))
      refute(subject.transaction_block?(block_without_send))
    end
  end

  describe '#transaction_receiver?' do
    it 'accepts an implicit, constant, or call receiver' do
      assert(subject.transaction_receiver?(nil))
      assert(subject.transaction_receiver?(parse_source('ApplicationRecord')))
      assert(subject.transaction_receiver?(parse_source('record.save')))
    end

    it 'rejects a literal receiver' do
      refute(subject.transaction_receiver?(parse_source('1')))
    end
  end

  describe '#exit_in_direct_transaction_body?' do
    context 'when return or next is directly inside the transaction' do
      let(:returned) { find_node('record.transaction { return 1 }', :return) }
      let(:skipped) { find_node('record.transaction { next }', :next) }

      it 'flags the exit and finds that transaction' do
        assert(subject.exit_in_direct_transaction_body?(returned))
        assert(subject.exit_in_direct_transaction_body?(skipped))
        assert_equal(:block, subject.direct_transaction_block_for(returned).type)
      end
    end

    context 'when the exit is outside or nested in another block' do
      let(:outside) { find_node('def finish; return 1; end', :return) }
      let(:call) { find_node('record.transaction { do_work }', :send) }

      let(:nested) do
        find_node("record.transaction do\n  items.each { return 1 }\nend", :return)
      end

      it 'ignores it' do
        refute(subject.exit_in_direct_transaction_body?(outside))
        refute(subject.exit_in_direct_transaction_body?(nested))
        refute(subject.exit_in_direct_transaction_body?(call))
        assert_nil(subject.direct_transaction_block_for(outside))
      end
    end
  end
end
