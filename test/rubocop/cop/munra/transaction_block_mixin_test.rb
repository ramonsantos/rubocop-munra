# frozen_string_literal: true

require 'test_helper'

class TransactionBlockMixinTest < Minitest::Test
  class Host
    include RuboCop::Cop::Munra::TransactionBlockMixin

    public :transaction_block?, :transaction_receiver?, :direct_transaction_block_for,
           :exit_in_direct_transaction_body?
  end

  def setup
    @host = Host.new
  end

  def test_recognizes_transaction_and_with_lock_blocks
    assert @host.transaction_block?(block_of('transaction { 1 }'))
    assert @host.transaction_block?(block_of('record.with_lock { 1 }'))
    assert @host.transaction_block?(block_of('ApplicationRecord.transaction { 1 }'))
  end

  def test_rejects_blocks_that_are_not_transactions
    refute @host.transaction_block?(block_of('save { 1 }'))
    refute @host.transaction_block?(block_of('1.transaction { 1 }'))
    refute @host.transaction_block?(block_without_send)
  end

  def block_without_send
    RuboCop::AST::BlockNode.new(
      :block,
      [nil, RuboCop::AST::Node.new(:args, []), nil]
    )
  end

  def test_transaction_receiver
    assert @host.transaction_receiver?(nil)
    assert @host.transaction_receiver?(parse_source('ApplicationRecord'))
    assert @host.transaction_receiver?(parse_source('record.save'))
    refute @host.transaction_receiver?(parse_source('1'))
  end

  def test_direct_return_and_next_inside_the_transaction
    returned = find_node('record.transaction { return 1 }', :return)
    skipped = find_node('record.transaction { next }', :next)

    assert @host.exit_in_direct_transaction_body?(returned)
    assert @host.exit_in_direct_transaction_body?(skipped)
    assert_equal block_of('record.transaction { return 1 }').type, @host.direct_transaction_block_for(returned).type
  end

  def test_ignores_exit_outside_or_nested_in_another_block
    outside = find_node('def finish; return 1; end', :return)
    nested = find_node("record.transaction do\n  items.each { return 1 }\nend", :return)
    call = find_node('record.transaction { do_work }', :send)

    refute @host.exit_in_direct_transaction_body?(outside)
    refute @host.exit_in_direct_transaction_body?(nested)
    refute @host.exit_in_direct_transaction_body?(call)
    assert_nil @host.direct_transaction_block_for(outside)
  end

  private

  def block_of(source)
    node = parse_source(source)
    node.block_type? ? node : node.each_node(:block).first
  end

  def find_node(source, type)
    parse_source(source).each_node(type).first
  end
end
