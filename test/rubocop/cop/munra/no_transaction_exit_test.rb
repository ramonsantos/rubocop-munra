# frozen_string_literal: true

require 'test_helper'

class NoTransactionExitTest < Minitest::Test
  COP = RuboCop::Cop::Munra::NoTransactionExit

  def test_registers_offense_for_return
    source = "ApplicationRecord.transaction do\n  return false\nend\n"
    offenses = inspect_cop(COP, source, 'app/models/foo.rb')

    assert_equal(1, offenses.size)
    assert_equal(format(COP::MSG, keyword: :return), offenses.first.message)
  end

  def test_registers_offense_for_next
    source = "record.with_lock do\n  next if skip?\nend\n"
    offenses = inspect_cop(COP, source, 'app/models/foo.rb')

    assert_equal(1, offenses.size)
    assert_equal(format(COP::MSG, keyword: :next), offenses.first.message)
  end

  def test_allows_exit_outside_or_nested_in_another_block
    source = "def finish\n  return false\nend\n" \
             "ApplicationRecord.transaction do\n  items.each { return false }\nend\n"
    offenses = inspect_cop(COP, source, 'app/models/foo.rb')

    assert_empty(offenses)
  end
end
