# frozen_string_literal: true

require 'test_helper'

describe 'generated Munra cop documentation' do
  let(:cops_index) { File.read(cops_index_path) }
  let(:munra_page) { File.read(munra_page_path) }

  let(:cops_index_path) do
    File.expand_path('../../../docs/modules/ROOT/pages/cops.adoc', __dir__)
  end

  let(:munra_page_path) do
    File.expand_path('../../../docs/modules/ROOT/pages/cops_munra.adoc', __dir__)
  end

  let(:default_config) do
    YAML.safe_load_file(
      RuboCop::Munra::Plugin.new.rules(nil).value,
      permitted_classes: [],
      aliases: false
    )
  end

  let(:expected_headings) do
    default_config.keys
                  .select { |key| key.start_with?('Munra/') }
                  .sort
                  .map { |key| "== #{key}" }
  end

  context 'when the AsciiDoc reference is present' do
    it 'lists the department and each enabled cop with documentation' do
      assert_includes(cops_index, 'cops_munra.adoc')
      assert_includes(munra_page, '= Munra')
      expected_headings.each { |heading| assert_includes(munra_page, heading) }
      refute_includes(munra_page, 'No documentation')
    end

    it 'keeps cop sections in alphabetical order' do
      positions = expected_headings.map { |heading| munra_page.index(heading) }

      assert(positions.all?)
      assert_equal(positions, positions.sort)
    end
  end
end
