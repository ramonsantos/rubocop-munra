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

  let(:expected_headings) do
    [
      '== Munra/AddressStateSelect',
      '== Munra/AdminPolicy',
      '== Munra/BuiltinValidationOptions',
      '== Munra/CustomValidator',
      '== Munra/EmailFormat',
      '== Munra/FlashSuccessLocaleName',
      '== Munra/FlashSuccessName',
      '== Munra/FullErrorMessages',
      '== Munra/LetLayout',
      '== Munra/NamedSubjectLayout',
      '== Munra/NoHumanAttributeName',
      '== Munra/NoInlineValidation',
      '== Munra/NoLeadingDot',
      '== Munra/NoSharedExamples',
      '== Munra/NoSpecMethod',
      '== Munra/NoTransactionExit',
      '== Munra/ServiceObject',
      '== Munra/SuccessErrorSiblings'
    ]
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
