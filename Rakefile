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
  require 'yard'
  require 'rubocop'
  require 'rubocop-munra'
  require 'rubocop/cops_documentation_generator'

  munra_cop_files = Dir[File.expand_path('lib/rubocop/cop/munra/*.rb', __dir__)]
  generator = CopsDocumentationGenerator.new(
    departments: ['Munra'],
    plugin_name: 'rubocop-munra'
  )

  # `CopsDocumentationGenerator#call` only loads an existing `.yardoc` database.
  # Parse Munra cop sources into the registry so class comments become AsciiDoc
  # without requiring a separate `yard` run first.
  generator.define_singleton_method(:call) do
    YARD::Registry.load!
    YARD.parse(munra_cop_files)
    departments.each { |department| print_cops_of_department(department) }
    print_table_of_contents
  ensure
    RuboCop::ConfigLoader.default_configuration = nil
  end

  generator.call
end

task default: [:test, :rubocop]
