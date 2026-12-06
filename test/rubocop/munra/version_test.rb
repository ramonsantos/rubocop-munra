# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Munra do
  describe '::VERSION' do
    let(:gemspec) { Gem::Specification.load(File.expand_path('../../../rubocop-munra.gemspec', __dir__)) }

    it 'matches the gemspec version' do
      assert_equal('1.0.0', RuboCop::Munra::VERSION)
      assert_equal('1.0.0', gemspec.version.to_s)
    end
  end

  describe '::STRING' do
    it 'matches VERSION' do
      assert_equal('1.0.0', RuboCop::Munra::STRING)
    end
  end
end
