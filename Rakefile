# frozen_string_literal: true

require 'bundler/gem_tasks'

desc 'Run the Minitest suite with SimpleCov started before the tests'
task :test do
  ruby '-Ilib:test -w test/suite.rb'
end

require 'rubocop/rake_task'

RuboCop::RakeTask.new

desc 'Generate AsciiDoc cop documentation from source comments and config/default.yml'
task :generate_cops_documentation do
  require 'rubocop'
  require 'rubocop-munra'
  require 'rubocop/cops_documentation_generator'

  CopsDocumentationGenerator.new(
    departments: %w[Munra],
    plugin_name: 'rubocop-munra'
  ).call
end

task default: %i[test rubocop]
