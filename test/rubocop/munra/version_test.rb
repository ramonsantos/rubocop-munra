# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Munra do
  describe '::VERSION' do
    it 'matches the gemspec version' do
      gemspec = Gem::Specification.load(
        File.expand_path('../../../rubocop-munra.gemspec', __dir__)
      )

      assert_match(/\A\d+\.\d+\.\d+\z/, RuboCop::Munra::VERSION)
      assert_equal(gemspec.version.to_s, RuboCop::Munra::VERSION)
    end
  end

  describe '::STRING' do
    it 'matches VERSION' do
      assert_equal(RuboCop::Munra::VERSION, RuboCop::Munra::STRING)
    end
  end
end
