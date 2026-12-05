# frozen_string_literal: true

require 'test_helper'

class PluginTest < Minitest::Test
  Engine = Struct.new(:engine)

  def setup
    @plugin = RuboCop::Munra::Plugin.new
  end

  def test_about
    about = @plugin.about

    assert_equal 'rubocop-munra', about.name
    assert_equal RuboCop::Munra::STRING, about.version
    assert_includes about.description, 'Rails application conventions'
  end

  def test_supported_only_for_rubocop
    assert @plugin.supported?(Engine.new(:rubocop))
    refute @plugin.supported?(Engine.new(:other))
  end

  def test_rules_point_at_the_default_config
    rules = @plugin.rules(nil)

    assert_equal :path, rules.type
    assert_equal :rubocop, rules.config_format
    assert_path_exists rules.value.to_s
    assert rules.value.to_s.end_with?('config/default.yml')
  end
end
