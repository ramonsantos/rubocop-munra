# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoHumanAttributeName do
  let(:filename) { 'app/helpers/foo_helper.rb' }
  let(:offense_message) { "Use `I18n.t('activerecord.attributes...')` instead of `human_attribute_name`." }

  let(:offenses) do
    inspect_cop(RuboCop::Cop::Munra::NoHumanAttributeName, source, filename)
  end

  context 'when human_attribute_name is called' do
    let(:source) { 'Student.human_attribute_name(:name)' }

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when the call is inside def self.human_attribute_name' do
    let(:filename) { 'app/models/student.rb' }
    let(:source) do
      <<~RUBY
        def self.human_attribute_name(attr)
          super || Other.human_attribute_name(attr)
        end
      RUBY
    end

    it 'allows the call' do
      assert_empty(offenses)
    end
  end

  context 'when the call is inside another singleton method' do
    let(:source) do
      <<~RUBY
        def self.label_for(attr)
          Student.human_attribute_name(attr)
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when the call is inside an instance human_attribute_name definition' do
    let(:filename) { 'app/models/student.rb' }
    let(:source) do
      <<~RUBY
        def human_attribute_name(attr)
          Other.human_attribute_name(attr)
        end
      RUBY
    end

    it 'allows the call' do
      assert_empty(offenses)
    end
  end

  context 'when I18n.t is used instead' do
    let(:source) { "I18n.t('activerecord.attributes.student.name')" }

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end
end
