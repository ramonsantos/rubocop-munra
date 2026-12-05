# frozen_string_literal: true

require 'test_helper'
require 'yaml'

describe 'loading rubocop-munra' do
  context 'when constants are loaded' do
    it 'defines the helpers and the plugin' do
      assert(RuboCop::Cop::Munra::AddressStateSelect)
      assert(RuboCop::Cop::Munra::AdminPolicy)
      assert(RuboCop::Cop::Munra::BuiltinValidationOptions)
      assert(RuboCop::Cop::Munra::ClassBodyHelper)
      assert(RuboCop::Cop::Munra::CustomValidator)
      assert(RuboCop::Cop::Munra::EmailFormat)
      assert(RuboCop::Cop::Munra::FlashSuccessLocaleName)
      assert(RuboCop::Cop::Munra::FlashSuccessName)
      assert(RuboCop::Cop::Munra::FullErrorMessages)

      assert(RuboCop::Cop::Munra::LetLayout)

      assert(RuboCop::Cop::Munra::NamedSubjectLayout)
      assert(RuboCop::Cop::Munra::NoHumanAttributeName)
      assert(RuboCop::Cop::Munra::NoInlineValidation)
      assert(RuboCop::Cop::Munra::NoLeadingDot)
      assert(RuboCop::Cop::Munra::NoSharedExamples)
      assert(RuboCop::Cop::Munra::NoSpecMethod)
      assert(RuboCop::Cop::Munra::NoTransactionExit)
      assert(RuboCop::Cop::Munra::RSpecHelpers)
      assert(RuboCop::Cop::Munra::ServiceObject)
      assert(RuboCop::Cop::Munra::SuccessErrorSiblings)
      assert(RuboCop::Cop::Munra::TransactionBlockMixin)
      assert(RuboCop::Munra::Plugin)
    end
  end

  describe 'config/default.yml' do
    subject { YAML.safe_load_file(path, permitted_classes: [], aliases: true) }

    let(:path) { RuboCop::Munra::Plugin.new.rules(nil).value }

    it 'enables the Munra department and registered cops' do
      assert(subject.dig('Munra', 'DocumentationBaseURL'))
      assert(subject.dig('Munra', 'DocumentationExtension'))
      assert_equal(true, subject.dig('Munra', 'Enabled'))
      assert_equal(true, subject.dig('Munra/AddressStateSelect', 'Enabled'))
      assert_equal(true, subject.dig('Munra/AdminPolicy', 'Enabled'))
      assert_equal(true, subject.dig('Munra/BuiltinValidationOptions', 'Enabled'))
      assert_equal(true, subject.dig('Munra/CustomValidator', 'Enabled'))
      assert_equal(true, subject.dig('Munra/EmailFormat', 'Enabled'))
      assert_equal(true, subject.dig('Munra/FlashSuccessLocaleName', 'Enabled'))
      assert_equal(true, subject.dig('Munra/FlashSuccessName', 'Enabled'))
      assert_equal(true, subject.dig('Munra/FullErrorMessages', 'Enabled'))

      assert_equal(true, subject.dig('Munra/LetLayout', 'Enabled'))

      assert_equal(true, subject.dig('Munra/NamedSubjectLayout', 'Enabled'))
      assert_equal(true, subject.dig('Munra/NoHumanAttributeName', 'Enabled'))
      assert_equal(true, subject.dig('Munra/NoInlineValidation', 'Enabled'))
      assert_equal(true, subject.dig('Munra/NoLeadingDot', 'Enabled'))
      assert_equal(true, subject.dig('Munra/NoSharedExamples', 'Enabled'))
      assert_equal(true, subject.dig('Munra/NoSpecMethod', 'Enabled'))
      assert_equal(true, subject.dig('Munra/NoTransactionExit', 'Enabled'))
      assert_equal(true, subject.dig('Munra/ServiceObject', 'Enabled'))
      assert_equal(true, subject.dig('Munra/SuccessErrorSiblings', 'Enabled'))
    end
  end
end
