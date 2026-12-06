# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::RSpecHelpers do
  subject do
    Class.new do
      include RuboCop::Cop::Munra::RSpecHelpers

      public :example_group?, :example?, :let?, :block_statement_children
    end.new
  end

  describe '#example_group?' do
    context 'when the block is describe or context' do
      it 'accepts describe and context blocks' do
        assert(subject.example_group?(parse_source('describe("model") { }')))
        assert(subject.example_group?(parse_source('context("when ready") { }')))
      end
    end

    context 'when the block is a focused, pending, or feature group' do
      it 'accepts fdescribe, xcontext, and feature' do
        assert(subject.example_group?(parse_source('fdescribe("model") { }')))
        assert(subject.example_group?(parse_source('xcontext("when ready") { }')))
        assert(subject.example_group?(parse_source('feature("checkout") { }')))
      end
    end

    context 'when the block is not an example group' do
      it 'rejects an example and a non-block' do
        refute(subject.example_group?(parse_source('it("works") { }')))
        refute(subject.example_group?(parse_source('1 + 1')))
      end
    end

    context 'when the block has no send' do
      it 'rejects a block that has no send' do
        refute(subject.example_group?(block_without_send))
      end
    end
  end

  describe '#example?' do
    context 'when the block is an example without a receiver' do
      it 'accepts it, specify, and example without a receiver' do
        assert(subject.example?(parse_source('it("works") { }')))
        assert(subject.example?(parse_source('specify("works") { }')))
        assert(subject.example?(parse_source('example("works") { }')))
      end
    end

    context 'when the block is a focused or pending example' do
      it 'accepts fit and xit without a receiver' do
        assert(subject.example?(parse_source('fit("works") { }')))
        assert(subject.example?(parse_source('xit("works") { }')))
      end
    end

    context 'when the block is not a bare example' do
      it 'rejects a receiver, a group, and a non-block' do
        refute(subject.example?(parse_source('list.it { }')))
        refute(subject.example?(parse_source('describe("model") { }')))
        refute(subject.example?(parse_source('1 + 1')))
      end
    end

    context 'when the block has no send' do
      it 'rejects a block that has no send' do
        refute(subject.example?(block_without_send))
      end
    end
  end

  describe '#let?' do
    context 'when the block is let or let! without a receiver' do
      it 'accepts let and let! without a receiver' do
        assert(subject.let?(parse_source('let(:name) { "Ada" }')))
        assert(subject.let?(parse_source('let!(:name) { "Ada" }')))
      end
    end

    context 'when the block is not a bare let' do
      it 'rejects a receiver, an example, and a non-block' do
        refute(subject.let?(parse_source('helper.let(:name) { "Ada" }')))
        refute(subject.let?(parse_source('it("works") { }')))
        refute(subject.let?(parse_source('1 + 1')))
      end
    end

    context 'when the block has no send' do
      it 'rejects a block that has no send' do
        refute(subject.let?(block_without_send))
      end
    end
  end

  describe '#block_statement_children' do
    context 'when the block is empty' do
      let(:node) { parse_source('it("empty") { }') }

      it 'returns nothing' do
        assert_empty(subject.block_statement_children(node))
      end
    end

    context 'when the block has one statement' do
      let(:node) { parse_source('it("one") { 1 }') }

      it 'returns the only statement' do
        assert_equal(1, subject.block_statement_children(node).size)
      end
    end

    context 'when the block has several statements' do
      let(:node) { parse_source("it(\"many\") do\n  1\n  2\nend") }

      it 'returns each statement' do
        assert_equal(2, subject.block_statement_children(node).size)
      end
    end
  end
end
