# frozen_string_literal: true

require 'simplecov'

SimpleCov.start do
  enable_coverage :branch
  add_filter '/test/'
  track_files 'lib/**/*.rb'
  minimum_coverage line: 100, branch: 100
  minimum_coverage_by_file line: 100, branch: 100
end

$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))

# Bundler loads the gemspec, and therefore this file, before SimpleCov starts.
# Execute it again so those lines are measured with the rest of lib/.
verbose = $VERBOSE
$VERBOSE = nil
load File.expand_path('../lib/rubocop/munra/version.rb', __dir__)
$VERBOSE = verbose

require 'minitest/autorun'
require 'minitest/spec'
require 'rubocop'
require 'rubocop-munra'
require 'yaml'

# Spec-style examples. `describe`, `let`, and `it` come from Minitest.
# `context` and `subject` match the same shape on top of that DSL.
class << Minitest::Spec
  alias context describe

  def subject(&)
    let(:subject, &)
  end
end

module Kernel
  def context(description, *extra, &)
    describe(description, *extra, &)
  end
end

# Builds a one-cop investigation and returns the offenses.
#
# Used by cop tests. Pass `cop_config` to override keys from `config/default.yml`
# without writing a temporary config file.
module CopTestHelper
  module_function

  # Parses Ruby with the same parser RuboCop uses.
  #
  # @param source [String]
  # @return [RuboCop::AST::Node]
  def parse_source(source)
    processed = RuboCop::ProcessedSource.new(source, RUBY_VERSION.to_f)
    raise("parse error: #{processed.diagnostics.map(&:message).join(', ')}") unless processed.valid_syntax?

    processed.ast
  end

  # @param cop_class [Class] a RuboCop::Cop::Base subclass
  # @param source [String] Ruby (or other) source to investigate
  # @param filename [String] path hint used by cops that branch on the file name
  # @param cop_config [Hash] optional config for this cop only
  # @return [Array<RuboCop::Cop::Offense>]
  def inspect_cop(cop_class, source, filename = 'test.rb', cop_config = {})
    config_hash = cop_config.empty? ? {} : { cop_class.cop_name => cop_config }
    config = RuboCop::Config.new(config_hash, '/')
    investigate(cop_class, source, filename, config)
  end

  # Like {#inspect_cop}, but merges this gem's `config/default.yml` first so
  # `Include` and other defaults are present.
  def inspect_cop_with_defaults(cop_class, source, filename = 'test.rb', cop_config = {})
    defaults = YAML.safe_load_file(
      RuboCop::Munra::Plugin.new.rules(nil).value,
      permitted_classes: [],
      aliases: false
    )

    merged = defaults.merge(
      cop_config.empty? ? {} : { cop_class.cop_name => defaults.fetch(cop_class.cop_name, {}).merge(cop_config) }
    )

    config = RuboCop::Config.new(merged, '/')
    investigate(cop_class, source, filename, config)
  end

  def investigate(cop_class, source, filename, config)
    cop = cop_class.new(config, nil)
    processed = RuboCop::ProcessedSource.new(source, config.target_ruby_version, filename)
    commissioner = RuboCop::Cop::Commissioner.new([cop], [], config)
    commissioner.investigate(processed).offenses
  end

  def messages_for(offenses)
    offenses.map(&:message)
  end

  def block_without_send
    RuboCop::AST::BlockNode.new(
      :block,
      [nil, RuboCop::AST::Node.new(:args, []), nil]
    )
  end
end

Minitest::Test.include(CopTestHelper)
