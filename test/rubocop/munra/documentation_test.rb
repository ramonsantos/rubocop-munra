# frozen_string_literal: true

require 'test_helper'
require 'fileutils'
require 'tmpdir'
require 'yard'
require 'rubocop/cops_documentation_generator'

describe CopsDocumentationGenerator do
  context 'when generating the Munra department pages' do
    let(:munra_cop_files) { Dir[File.expand_path('../../../lib/rubocop/cop/munra/*.rb', __dir__)] }
    let(:output_dir) { Dir.mktmpdir }
    let(:generator) do
      CopsDocumentationGenerator.new(
        departments: %w[Munra],
        plugin_name: 'rubocop-munra',
        base_dir: output_dir
      )
    end
    let(:cops_index) { File.read(File.join(output_dir, 'docs/modules/ROOT/pages/cops.adoc')) }
    let(:munra_page) { File.read(File.join(output_dir, 'docs/modules/ROOT/pages/cops_munra.adoc')) }

    after { FileUtils.remove_entry(output_dir) if File.directory?(output_dir) }

    it 'writes the Munra department page with each cop documented' do
      files = munra_cop_files
      previous_configuration = RuboCop::ConfigLoader.default_configuration

      generator.define_singleton_method(:call) do
        YARD::Registry.load!
        YARD.parse(files)
        departments.each { |department| print_cops_of_department(department) }
        print_table_of_contents
      end
      generator.call

      assert_includes(cops_index, 'cops_munra.adoc')
      assert_includes(munra_page, '= Munra')
      assert_includes(munra_page, '== Munra/LetLayout')
      assert_includes(munra_page, '== Munra/NamedSubjectLayout')
      assert_includes(munra_page, '== Munra/NoHumanAttributeName')
      assert_includes(munra_page, '== Munra/NoLeadingDot')
      assert_includes(munra_page, '== Munra/NoSpecMethod')
      assert_includes(munra_page, '== Munra/NoTransactionExit')
      assert_includes(munra_page, '== Munra/SuccessErrorSiblings')
      refute_includes(munra_page, 'No documentation')
    ensure
      RuboCop::ConfigLoader.default_configuration = previous_configuration
    end
  end
end
