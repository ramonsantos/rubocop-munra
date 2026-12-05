# frozen_string_literal: true

require 'test_helper'
require 'tmpdir'
require 'rubocop/cops_documentation_generator'

describe CopsDocumentationGenerator do
  it 'writes the Munra department page' do
    Dir.mktmpdir do |dir|
      CopsDocumentationGenerator.new(
        departments: %w[Munra],
        plugin_name: 'rubocop-munra',
        base_dir: dir
      ).call

      assert_includes(
        File.read(File.join(dir, 'docs/modules/ROOT/pages/cops_munra.adoc')),
        '= Munra'
      )
      assert_includes(
        File.read(File.join(dir, 'docs/modules/ROOT/pages/cops.adoc')),
        'cops_munra.adoc'
      )
    end
  end
end
