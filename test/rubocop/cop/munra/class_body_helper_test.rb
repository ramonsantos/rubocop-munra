# frozen_string_literal: true

require 'test_helper'

class ClassBodyHelperTest < Minitest::Test
  class Host
    include RuboCop::Cop::Munra::ClassBodyHelper

    public :class_body_statements
  end

  def setup
    @host = Host.new
  end

  def test_empty_class_has_no_statements
    class_node = parse_source("class Foo\nend")

    assert_empty @host.class_body_statements(class_node)
  end

  def test_single_statement_is_wrapped
    class_node = parse_source("class Foo\n  def a; end\nend")
    statements = @host.class_body_statements(class_node)

    assert_equal 1, statements.size
    assert statements.first.def_type?
  end

  def test_begin_body_returns_each_statement
    class_node = parse_source("class Foo\n  def a; end\n  def b; end\nend")
    statements = @host.class_body_statements(class_node)

    assert_equal 2, statements.size
    assert statements.all?(&:def_type?)
  end
end
