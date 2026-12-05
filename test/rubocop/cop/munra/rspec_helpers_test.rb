# frozen_string_literal: true

require 'test_helper'

class RSpecHelpersTest < Minitest::Test
  class Host
    include RuboCop::Cop::Munra::RSpecHelpers

    public :example_group?, :example?, :let?, :block_statement_children
  end

  def setup
    @host = Host.new
  end

  def test_example_group
    assert @host.example_group?(parse_source('describe("model") { }'))
    assert @host.example_group?(parse_source('context("when ready") { }'))
    refute @host.example_group?(parse_source('it("works") { }'))
    refute @host.example_group?(parse_source('1 + 1'))
  end

  def test_example_without_receiver
    assert @host.example?(parse_source('it("works") { }'))
    assert @host.example?(parse_source('specify("works") { }'))
    assert @host.example?(parse_source('example("works") { }'))
  end

  def test_example_rejects_other_nodes
    refute @host.example?(parse_source('list.it { }'))
    refute @host.example?(parse_source('describe("model") { }'))
    refute @host.example?(parse_source('1 + 1'))
  end

  def test_predicates_reject_a_block_without_a_send
    refute @host.example?(block_without_send)
    refute @host.example_group?(block_without_send)
    refute @host.let?(block_without_send)
  end

  def block_without_send
    RuboCop::AST::BlockNode.new(
      :block,
      [nil, RuboCop::AST::Node.new(:args, []), nil]
    )
  end

  def test_let_without_receiver
    assert @host.let?(parse_source('let(:name) { "Ada" }'))
    assert @host.let?(parse_source('let!(:name) { "Ada" }'))
    refute @host.let?(parse_source('helper.let(:name) { "Ada" }'))
    refute @host.let?(parse_source('it("works") { }'))
    refute @host.let?(parse_source('1 + 1'))
  end

  def test_block_statement_children
    empty = parse_source('it("empty") { }')
    single = parse_source('it("one") { 1 }')
    several = parse_source("it(\"many\") do\n  1\n  2\nend")

    assert_empty @host.block_statement_children(empty)
    assert_equal 1, @host.block_statement_children(single).size
    assert_equal 2, @host.block_statement_children(several).size
  end
end
