# frozen_string_literal: true

require 'test_helper'

EXPECTED_MUNRA_DOC_HEADINGS = [
  '== Munra/AddressFieldsOrder',
  '== Munra/AddressStateSelect',
  '== Munra/AdminPolicy',
  '== Munra/BrazilianStateInclusion',
  '== Munra/BuiltinValidationOptions',
  '== Munra/CustomValidator',
  '== Munra/DigitsOnlyAttributes',
  '== Munra/EmailFormat',
  '== Munra/FlashSuccessLocaleName',
  '== Munra/FlashSuccessName',
  '== Munra/FullErrorMessages',
  '== Munra/LetLayout',
  '== Munra/LiteralExpectation',
  '== Munra/ModelSpecStructure',
  '== Munra/NamedSubjectLayout',
  '== Munra/NoCurrentDateInSystemSpec',
  '== Munra/NoHumanAttributeName',
  '== Munra/NoInlineValidation',
  '== Munra/NoLeadingDot',
  '== Munra/NoMixedExampleSiblings',
  '== Munra/NoSharedExamples',
  '== Munra/NoSpecMethod',
  '== Munra/NoTransactionExit',
  '== Munra/OneExamplePerContext',
  '== Munra/PolicyBlankDeny',
  '== Munra/ServiceObject',
  '== Munra/SingleLineBoolean',
  '== Munra/SuccessErrorSiblings',
  '== Munra/ValidationsBeforeCallbacks'
].freeze

describe 'generated Munra cop documentation' do
  let(:cops_index) { File.read(cops_index_path) }
  let(:cops_index_path) { File.expand_path('../../../docs/modules/ROOT/pages/cops.adoc', __dir__) }
  let(:expected_headings) { EXPECTED_MUNRA_DOC_HEADINGS }
  let(:munra_page) { File.read(munra_page_path) }
  let(:munra_page_path) { File.expand_path('../../../docs/modules/ROOT/pages/cops_munra.adoc', __dir__) }

  context 'when the AsciiDoc reference is present' do
    it 'lists the department and each enabled cop with documentation' do
      assert_includes(cops_index, 'cops_munra.adoc')
      assert_includes(munra_page, '= Munra')
      refute_includes(munra_page, 'No documentation')
    end

    it 'keeps cop sections in alphabetical order' do
      assert_equal(expected_headings, munra_page.scan(%r{^== Munra/.+$}))
    end
  end
end
