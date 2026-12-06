# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::ClassBodyHelper do
  subject do
    Class.new do
      include RuboCop::Cop::Munra::ClassBodyHelper

      public :class_body_statements
    end.new
  end

  def statements_in(source)
    subject.class_body_statements(parse_source(source))
  end

  context 'when the class has no body' do
    it 'returns no statements' do
      assert_empty(statements_in("class Foo\nend"))
    end
  end

  context 'when the class has one statement' do
    let(:statements) do
      statements_in("class Foo\n  def a; end\nend")
    end

    it 'wraps that statement' do
      assert_equal(1, statements.size)
      assert(statements.first.def_type?)
    end
  end

  context 'when the class has several statements' do
    let(:statements) do
      statements_in("class Foo\n  def a; end\n  def b; end\nend")
    end

    it 'returns each statement' do
      assert_equal(2, statements.size)
      assert(statements.all?(&:def_type?))
    end
  end

  context 'when the module has one statement' do
    let(:statements) do
      statements_in("module Foo\n  def a; end\nend")
    end

    it 'wraps that statement' do
      assert_equal(1, statements.size)
      assert(statements.first.def_type?)
    end
  end
end
