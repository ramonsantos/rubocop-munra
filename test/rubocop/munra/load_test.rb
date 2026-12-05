# frozen_string_literal: true

require 'test_helper'
require 'yaml'

class LoadTest < Minitest::Test
  def test_entrypoint_loads_helpers_and_plugin
    assert RuboCop::Cop::Munra::ClassBodyHelper
    assert RuboCop::Cop::Munra::RSpecHelpers
    assert RuboCop::Cop::Munra::TransactionBlockMixin
    assert RuboCop::Munra::Plugin
  end

  def test_default_config_enables_the_munra_department
    path = RuboCop::Munra::Plugin.new.rules(nil).value
    config = YAML.safe_load_file(path, permitted_classes: [], aliases: true)

    assert_equal true, config.dig('Munra', 'Enabled')
    assert config.dig('Munra', 'DocumentationBaseURL')
    assert config.dig('Munra', 'DocumentationExtension')
    assert_nil config.keys.grep(%r{\AMunra/}).first
  end
end
