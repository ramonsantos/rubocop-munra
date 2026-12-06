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
  # @param cop_config [Hash] optional config for this cop only; merged over
  #   `config/default.yml` for that cop
  # @return [Array<RuboCop::Cop::Offense>]
  def inspect_cop(cop_class, source, filename = 'test.rb', cop_config = {})
    investigate(cop_class, source, filename, build_cop_config(cop_class, cop_config))
  end

  # @deprecated Use {#inspect_cop}; it already merges gem defaults.
  def inspect_cop_with_defaults(cop_class, source, filename = 'test.rb', cop_config = {})
    inspect_cop(cop_class, source, filename, cop_config)
  end

  def default_config_path
    RuboCop::Munra::Plugin.new.rules(nil).value.to_s
  end

  def build_cop_config(cop_class, cop_config = {})
    defaults = YAML.safe_load_file(default_config_path, permitted_classes: [], aliases: false)
    merged = defaults.merge(
      'AllCops' => { 'TargetRubyVersion' => RUBY_VERSION.to_f }
    )

    unless cop_config.empty?
      cop_name = cop_class.cop_name
      merged[cop_name] = defaults.fetch(cop_name, {}).merge(cop_config)
    end

    RuboCop::Config.new(merged, default_config_path)
  end

  def investigate(cop_class, source, filename, config)
    cop = cop_class.new(config, nil)
    processed = RuboCop::ProcessedSource.new(source, config.target_ruby_version, filename)
    commissioner = RuboCop::Cop::Commissioner.new([cop], [], { raise_error: true })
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
