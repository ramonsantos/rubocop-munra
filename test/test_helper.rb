# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)

require 'minitest/autorun'
require 'rubocop'
require 'rubocop-munra'

module CopTestHelper
  module_function

  def inspect_cop(cop_class, source, filename = 'test.rb', cop_config = {})
    config_hash = cop_config.empty? ? {} : { cop_class.cop_name => cop_config }
    config = RuboCop::Config.new(config_hash, '/')
    cop = cop_class.new(config, nil)
    processed = RuboCop::ProcessedSource.new(source, config.target_ruby_version, filename)
    commissioner = RuboCop::Cop::Commissioner.new([cop], [], config)
    commissioner.investigate(processed).offenses
  end
end

class Minitest::Test
  include CopTestHelper
end