# frozen_string_literal: true

require 'test_helper'

describe 'loading rubocop-munra' do
  context 'when constants are loaded' do
    context 'when helper constants are defined' do
      it 'defines the helpers and the plugin' do
        assert(RuboCop::Cop::Munra::BodyStatements)
        assert(RuboCop::Cop::Munra::ClassBodyHelper)
        assert(RuboCop::Cop::Munra::ModelScopeNames)
        assert(RuboCop::Cop::Munra::ModelSpecSectionChecks)
        assert(RuboCop::Cop::Munra::RSpecHelpers)
        assert(RuboCop::Cop::Munra::TransactionBlockMixin)
        assert(RuboCop::Munra::Plugin)
      end
    end

    context 'when Munra cop constants are defined' do
      it 'defines the Munra cops' do
        assert(RuboCop::Cop::Munra::AddressFieldsOrder)
        assert(RuboCop::Cop::Munra::AddressStateSelect)
        assert(RuboCop::Cop::Munra::AdminPolicy)
        assert(RuboCop::Cop::Munra::BrazilianStateInclusion)
        assert(RuboCop::Cop::Munra::BuiltinValidationOptions)
        assert(RuboCop::Cop::Munra::CustomValidator)
        assert(RuboCop::Cop::Munra::DigitsOnlyAttributes)
        assert(RuboCop::Cop::Munra::EmailFormat)
        assert(RuboCop::Cop::Munra::FlashSuccessLocaleName)
        assert(RuboCop::Cop::Munra::FlashSuccessName)
        assert(RuboCop::Cop::Munra::FullErrorMessages)
        assert(RuboCop::Cop::Munra::LetLayout)
        assert(RuboCop::Cop::Munra::LiteralExpectation)
        assert(RuboCop::Cop::Munra::ModelSpecStructure)
        assert(RuboCop::Cop::Munra::NamedSubjectLayout)
        assert(RuboCop::Cop::Munra::NoCurrentDateInSystemSpec)
        assert(RuboCop::Cop::Munra::NoHumanAttributeName)
        assert(RuboCop::Cop::Munra::NoInlineValidation)
        assert(RuboCop::Cop::Munra::NoLeadingDot)
        assert(RuboCop::Cop::Munra::NoMixedExampleSiblings)
        assert(RuboCop::Cop::Munra::NoSharedExamples)
        assert(RuboCop::Cop::Munra::NoSpecMethod)
        assert(RuboCop::Cop::Munra::NoTransactionExit)
        assert(RuboCop::Cop::Munra::OneExamplePerContext)
        assert(RuboCop::Cop::Munra::PolicyBlankDeny)
        assert(RuboCop::Cop::Munra::ServiceObject)
        assert(RuboCop::Cop::Munra::SingleLineBoolean)
        assert(RuboCop::Cop::Munra::SuccessErrorSiblings)
        assert(RuboCop::Cop::Munra::ValidationsBeforeCallbacks)
      end
    end
  end

  describe 'config/default.yml' do
    subject { YAML.safe_load_file(path, permitted_classes: [], aliases: false) }

    let(:path) { RuboCop::Munra::Plugin.new.rules(nil).value }

    context 'when reading department options' do
      it 'enables the Munra department' do
        assert(subject.dig('Munra', 'DocumentationBaseURL'))
        assert(subject.dig('Munra', 'DocumentationExtension'))
        assert_equal(true, subject.dig('Munra', 'Enabled'))
      end
    end

    context 'when reading registered cop Enabled flags' do
      it 'enables the registered cops' do
        assert_equal(true, subject.dig('Munra/AddressFieldsOrder', 'Enabled'))
        assert_equal(true, subject.dig('Munra/AddressStateSelect', 'Enabled'))
        assert_equal(true, subject.dig('Munra/AdminPolicy', 'Enabled'))
        assert_equal(true, subject.dig('Munra/BrazilianStateInclusion', 'Enabled'))
        assert_equal(true, subject.dig('Munra/BuiltinValidationOptions', 'Enabled'))
        assert_equal(true, subject.dig('Munra/CustomValidator', 'Enabled'))
        assert_equal(true, subject.dig('Munra/DigitsOnlyAttributes', 'Enabled'))
        assert_equal(true, subject.dig('Munra/EmailFormat', 'Enabled'))
        assert_equal(true, subject.dig('Munra/FlashSuccessLocaleName', 'Enabled'))
        assert_equal(true, subject.dig('Munra/FlashSuccessName', 'Enabled'))
        assert_equal(true, subject.dig('Munra/FullErrorMessages', 'Enabled'))
        assert_equal(true, subject.dig('Munra/LetLayout', 'Enabled'))
        assert_equal(true, subject.dig('Munra/LiteralExpectation', 'Enabled'))
        assert_equal(true, subject.dig('Munra/ModelSpecStructure', 'Enabled'))
        assert_equal(true, subject.dig('Munra/NamedSubjectLayout', 'Enabled'))
        assert_equal(true, subject.dig('Munra/NoCurrentDateInSystemSpec', 'Enabled'))
        assert_equal(true, subject.dig('Munra/NoHumanAttributeName', 'Enabled'))
        assert_equal(true, subject.dig('Munra/NoInlineValidation', 'Enabled'))
        assert_equal(true, subject.dig('Munra/NoLeadingDot', 'Enabled'))
        assert_equal(true, subject.dig('Munra/NoMixedExampleSiblings', 'Enabled'))
        assert_equal(true, subject.dig('Munra/NoSharedExamples', 'Enabled'))
        assert_equal(true, subject.dig('Munra/NoSpecMethod', 'Enabled'))
        assert_equal(true, subject.dig('Munra/NoTransactionExit', 'Enabled'))
        assert_equal(true, subject.dig('Munra/OneExamplePerContext', 'Enabled'))
        assert_equal(true, subject.dig('Munra/PolicyBlankDeny', 'Enabled'))
        assert_equal(true, subject.dig('Munra/ServiceObject', 'Enabled'))
        assert_equal(true, subject.dig('Munra/SingleLineBoolean', 'Enabled'))
        assert_equal(true, subject.dig('Munra/SuccessErrorSiblings', 'Enabled'))
        assert_equal(true, subject.dig('Munra/ValidationsBeforeCallbacks', 'Enabled'))
      end
    end

    context 'when reading scoped cop defaults' do
      it 'sets VersionAdded and Include defaults for scoped cops' do
        assert_equal('1.0.0', subject.dig('Munra/AddressFieldsOrder', 'VersionAdded'))
        assert_equal('0.2.0', subject.dig('Munra/NoSpecMethod', 'VersionAdded'))
        assert_equal('1.0.0', subject.dig('Munra/AdminPolicy', 'VersionChanged'))
        assert_equal(['**/*.erb', '**/*.html.erb'], subject.dig('Munra/AddressFieldsOrder', 'Include'))
        assert_equal(['**/*.erb', '**/*.html.erb'], subject.dig('Munra/AddressStateSelect', 'Include'))
        assert_equal(['app/models/**/*.rb'], subject.dig('Munra/BrazilianStateInclusion', 'Include'))
        assert_equal(['app/models/**/*.rb'], subject.dig('Munra/DigitsOnlyAttributes', 'Include'))
        assert_equal(['app/models/**/*.rb'], subject.dig('Munra/EmailFormat', 'Include'))
        assert_equal(['app/models/**/*.rb'], subject.dig('Munra/ValidationsBeforeCallbacks', 'Include'))
        assert_equal(['app/policies/**/*.rb'], subject.dig('Munra/PolicyBlankDeny', 'Include'))
        assert_equal(['app/policies/admin/**/*.rb'], subject.dig('Munra/AdminPolicy', 'Include'))
        assert_equal(['app/validators/**/*.rb'], subject.dig('Munra/CustomValidator', 'Include'))
        assert_equal(['**/spec/**/*.rb'], subject.dig('Munra/FullErrorMessages', 'Include'))
        assert_equal(['**/spec/**/*.rb'], subject.dig('Munra/LetLayout', 'Include'))
        assert_equal(['**/spec/**/*.rb'], subject.dig('Munra/LiteralExpectation', 'Include'))
        assert_equal(['**/spec/**/*.rb'], subject.dig('Munra/NamedSubjectLayout', 'Include'))
        assert_equal(['**/spec/**/*.rb'], subject.dig('Munra/NoMixedExampleSiblings', 'Include'))
        assert_equal(['**/spec/**/*.rb'], subject.dig('Munra/NoSharedExamples', 'Include'))
        assert_equal(['**/spec/**/*.rb'], subject.dig('Munra/NoSpecMethod', 'Include'))
        assert_equal(['**/spec/**/*.rb'], subject.dig('Munra/OneExamplePerContext', 'Include'))
        assert_equal(['**/spec/**/*.rb'], subject.dig('Munra/SuccessErrorSiblings', 'Include'))
        assert_equal(['**/spec/models/**/*_spec.rb'], subject.dig('Munra/ModelSpecStructure', 'Include'))
        assert_equal(['**/spec/system/**/*.rb'], subject.dig('Munra/NoCurrentDateInSystemSpec', 'Include'))
        assert_equal(['config/locales/**/*.yml'], subject.dig('Munra/FlashSuccessLocaleName', 'Include'))
        assert(subject.dig('Munra/BuiltinValidationOptions', 'AllowedKeys'))
        assert(subject.dig('Munra/NamedSubjectLayout', 'HttpMethods'))
        assert(subject.dig('Munra/NoSharedExamples', 'ForbiddenMethods'))
        assert(subject.dig('Munra/NoTransactionExit', 'TransactionMethods'))
        assert(subject.dig('Munra/SuccessErrorSiblings', 'AllowedContextNames'))
      end
    end
  end
end
