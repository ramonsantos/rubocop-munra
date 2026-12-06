# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::BodyStatements do
  context 'when the node has no body' do
    it 'returns nothing' do
      assert_empty(RuboCop::Cop::Munra::BodyStatements.for(parse_source("class Foo\nend")))
    end
  end

  context 'when the node has one statement' do
    let(:statements) { RuboCop::Cop::Munra::BodyStatements.for(parse_source("class Foo\n  def a; end\nend")) }

    it 'wraps that statement' do
      assert_equal(1, statements.size)
    end
  end

  context 'when the node has several statements' do
    let(:statements) { RuboCop::Cop::Munra::BodyStatements.for(parse_source("class Foo\n  def a; end\n  def b; end\nend")) }

    it 'returns each statement' do
      assert_equal(2, statements.size)
    end
  end
end
