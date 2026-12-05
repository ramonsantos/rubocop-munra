# frozen_string_literal: true

require 'test_helper'

class RubocopMunraTest < Minitest::Test
  def test_version
    assert_equal '0.1.0', RuboCop::Munra::VERSION
  end
end