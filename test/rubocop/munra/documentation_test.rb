# frozen_string_literal: true

require 'test_helper'
require 'tmpdir'
require 'rubocop/cops_documentation_generator'

class DocumentationTest < Minitest::Test
  def test_generates_the_munra_department_page
    Dir.mktmpdir do |dir|
      generate(dir)

      page = File.read(File.join(dir, 'docs/modules/ROOT/pages/cops_munra.adoc'))
      index = File.read(File.join(dir, 'docs/modules/ROOT/pages/cops.adoc'))

      assert_includes page, '= Munra'
      assert_includes index, 'cops_munra.adoc'
    end
  end

  private

  def generate(dir)
    CopsDocumentationGenerator.new(
      departments: %w[Munra],
      plugin_name: 'rubocop-munra',
      base_dir: dir
    ).call
  end
end
