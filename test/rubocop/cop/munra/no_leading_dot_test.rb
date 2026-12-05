# frozen_string_literal: true

require 'test_helper'

class NoLeadingDotTest < Minitest::Test
  def test_registers_offense
    offenses = inspect_cop(
      RuboCop::Cop::Munra::NoLeadingDot,
      <<~RUBY
        foo
          .bar
      RUBY
    )

    assert_equal(1, offenses.size)
    assert_equal('Do not break method chains with a leading dot on a new line.', offenses.first.message)
  end

  def test_skips_comment_lines
    offenses = inspect_cop(
      RuboCop::Cop::Munra::NoLeadingDot,
      <<~RUBY
        foo
          # .not_an_offense
          .bar
      RUBY
    )

    assert_equal(1, offenses.size)
  end
end
