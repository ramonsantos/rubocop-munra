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

  context 'when the AsciiDoc reference is present' do
    it 'lists the department and each enabled cop with documentation' do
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
    end
  end
end
