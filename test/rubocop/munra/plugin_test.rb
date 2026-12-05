# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Munra::Plugin do
  subject { RuboCop::Munra::Plugin.new }

  let(:engine) { Struct.new(:engine) }

  describe '#about' do
    let(:about) { subject.about }

    it 'names the gem and its version' do
      assert_includes(about.description, 'Rails application conventions')
      assert_equal('rubocop-munra', about.name)
      assert_equal(RuboCop::Munra::STRING, about.version)
    end
  end

  describe '#supported?' do
    context 'when the engine is rubocop' do
      it 'is supported' do
        assert(subject.supported?(engine.new(:rubocop)))
      end
    end

    context 'when the engine is something else' do
      it 'is not supported' do
        refute(subject.supported?(engine.new(:other)))
      end
    end
  end

  describe '#rules' do
    subject { RuboCop::Munra::Plugin.new.rules(nil) }

    it 'points at config/default.yml' do
      assert_equal(:rubocop, subject.config_format)
      assert_equal(:path, subject.type)
      assert(subject.value.to_s.end_with?('config/default.yml'))
      assert_path_exists(subject.value.to_s)
    end
  end
end
