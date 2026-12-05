# frozen_string_literal: true

require 'test_helper'

class NoHumanAttributeNameTest < Minitest::Test
  def test_registers_offense
    offenses = inspect_cop(
      RuboCop::Cop::Munra::NoHumanAttributeName,
      'Student.human_attribute_name(:name)',
      'app/helpers/foo_helper.rb'
    )

    assert_equal(1, offenses.size)
    assert_equal(RuboCop::Cop::Munra::NoHumanAttributeName::MSG, offenses.first.message)
  end

  def test_allows_call_inside_human_attribute_name_definition
    offenses = inspect_cop(
      RuboCop::Cop::Munra::NoHumanAttributeName,
      <<~RUBY,
        def self.human_attribute_name(attr)
          super || Other.human_attribute_name(attr)
        end
      RUBY
      'app/models/student.rb'
    )

    assert_empty(offenses)
  end

  def test_registers_offense_inside_other_singleton_method
    offenses = inspect_cop(
      RuboCop::Cop::Munra::NoHumanAttributeName,
      <<~RUBY,
        def self.label_for(attr)
          Student.human_attribute_name(attr)
        end
      RUBY
      'app/helpers/foo_helper.rb'
    )

    assert_equal(1, offenses.size)
  end
end
