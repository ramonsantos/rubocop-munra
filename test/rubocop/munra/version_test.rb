# frozen_string_literal: true

require 'test_helper'

class VersionTest < Minitest::Test
  def test_version_string
    assert_equal '0.1.0', RuboCop::Munra::VERSION
  end

  def test_string_matches_version
    assert_equal RuboCop::Munra::VERSION, RuboCop::Munra::STRING
  end
end
