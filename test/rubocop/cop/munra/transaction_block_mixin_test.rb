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
        :exit_in_direct_transaction_body?,
        :transaction_methods
      )
    end.new
  end

  def block_of(source)
    node = parse_source(source)
    return node if node.block_type? || node.numblock_type? || node.itblock_type?

    node.each_node(:block, :numblock, :itblock).first
  end

  def find_node(source, type)
    parse_source(source).each_node(type).first
  end

  def receiver_of(source)
    parse_source(source).each_node(:send, :csend).first.receiver
  end

  describe '#transaction_methods' do
    context 'when the host has no cop_config' do
      it 'falls back to TRANSACTION_METHODS' do
        assert_equal([:transaction, :with_lock], subject.transaction_methods)
      end
    end

    context 'when the host exposes TransactionMethods in cop_config' do
      subject do
        Class.new do
          include(RuboCop::Cop::Munra::TransactionBlockMixin)

          def cop_config
            { 'TransactionMethods' => ['transaction'] }
          end

          public :transaction_methods, :transaction_block?
        end.new
      end

      it 'uses the configured method list' do
        assert_equal([:transaction], subject.transaction_methods)
        assert(subject.transaction_block?(block_of('transaction { 1 }')))
        refute(subject.transaction_block?(block_of('record.with_lock { 1 }')))
      end
    end
  end

  describe '#transaction_block?' do
    context 'when the block opens a transaction' do
      it 'accepts transaction and with_lock' do
        assert(subject.transaction_block?(block_of('transaction { 1 }')))
        assert(subject.transaction_block?(block_of('record.with_lock { 1 }')))
        assert(subject.transaction_block?(block_of('ApplicationRecord.transaction { 1 }')))
      end
    end

    context 'when the block is not a transaction' do
      it 'rejects a plain call, a literal receiver, and a block without a send' do
        refute(subject.transaction_block?(block_of('save { 1 }')))
        refute(subject.transaction_block?(block_of('1.transaction { 1 }')))
        refute(subject.transaction_block?(block_without_send))
      end
    end

    context 'when the node is not a block' do
      it 'rejects a send node' do
        refute(subject.transaction_block?(parse_source('transaction')))
      end
    end
  end

  describe '#transaction_receiver?' do
    context 'when the receiver is allowed' do
      it 'accepts an implicit, constant, call, local, ivar, self, or csend receiver' do
        assert(subject.transaction_receiver?(nil))
        assert(subject.transaction_receiver?(parse_source('ApplicationRecord')))
        assert(subject.transaction_receiver?(parse_source('record.save')))
        assert(subject.transaction_receiver?(receiver_of('user = build; user.with_lock { 1 }')))
        assert(subject.transaction_receiver?(receiver_of('@record.with_lock { 1 }')))
        assert(subject.transaction_receiver?(receiver_of('self.transaction { 1 }')))
        assert(subject.transaction_receiver?(receiver_of('user&.with_lock { 1 }')))
      end
    end

    context 'when the receiver is a literal' do
      it 'rejects a literal receiver' do
        refute(subject.transaction_receiver?(parse_source('1')))
        refute(subject.transaction_receiver?(parse_source('"x"')))
        refute(subject.transaction_receiver?(parse_source('nil')))
      end
    end
  end

  describe '#exit_in_direct_transaction_body?' do
    context 'when return or next is directly inside the transaction' do
      let(:returned) { find_node('record.transaction { return 1 }', :return) }
      let(:skipped) { find_node('record.transaction { next }', :next) }

      it 'flags the exit and finds that transaction' do
        assert_equal(:block, subject.direct_transaction_block_for(returned).type)
        assert(subject.exit_in_direct_transaction_body?(returned))
        assert(subject.exit_in_direct_transaction_body?(skipped))
      end
    end

    context 'when return is inside a transaction numblock' do
      let(:returned) { find_node('record.transaction { return _1 }', :return) }

      it 'flags the exit' do
        assert(subject.exit_in_direct_transaction_body?(returned))
        assert_equal(:numblock, subject.direct_transaction_block_for(returned).type)
      end
    end

    context 'when return is inside a transaction with a local receiver' do
      let(:returned) do
        find_node("user = build\nuser.with_lock { return false }", :return)
      end

      it 'flags the exit' do
        assert(subject.exit_in_direct_transaction_body?(returned))
      end
    end

    if RUBY_VERSION >= '3.4'
      context 'when return is inside a transaction itblock' do
        let(:returned) { find_node('record.transaction { return it }', :return) }

        it 'flags the exit' do
          assert(subject.exit_in_direct_transaction_body?(returned))
          assert_equal(:itblock, subject.direct_transaction_block_for(returned).type)
        end
      end
    end

    context 'when the exit is outside or nested in another block' do
      let(:outside) { find_node('def finish; return 1; end', :return) }
      let(:call) { find_node('record.transaction { do_work }', :send) }

      let(:nested) do
        find_node("record.transaction do\n  items.each { return 1 }\nend", :return)
      end

      it 'ignores it' do
        assert_nil(subject.direct_transaction_block_for(outside))
        refute(subject.exit_in_direct_transaction_body?(call))
        refute(subject.exit_in_direct_transaction_body?(nested))
        refute(subject.exit_in_direct_transaction_body?(outside))
      end
    end
  end
end
