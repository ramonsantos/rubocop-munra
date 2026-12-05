# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Munra do
  describe '::VERSION' do
    it 'is the gem version' do
      assert_equal('0.1.0', RuboCop::Munra::VERSION)
    end
  end

  describe '::STRING' do
    it 'matches VERSION' do
      assert_equal(RuboCop::Munra::VERSION, RuboCop::Munra::STRING)
    end
  end
end
