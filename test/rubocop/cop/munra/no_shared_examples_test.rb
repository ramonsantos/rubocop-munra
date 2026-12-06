# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoSharedExamples do
  subject do
    inspect_cop(RuboCop::Cop::Munra::NoSharedExamples, source, 'spec/models/foo_spec.rb')
  end

  let(:offense_message) { 'Do not use shared examples or shared contexts in specs.' }

  context 'when shared_examples is called without a receiver' do
    let(:source) do
      <<~RUBY
        shared_examples 'a model' do
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(offense_message, subject.first.message)
    end
  end

  context 'when include_examples is called without a receiver' do
    let(:source) do
      <<~RUBY
        include_examples 'a model'
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(offense_message, subject.first.message)
    end
  end

  context 'when shared_examples is chained from describe' do
    let(:source) do
      <<~RUBY
        describe.shared_examples 'a model' do
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(offense_message, subject.first.message)
    end
  end

  context 'when include_context is chained from context' do
    let(:source) do
      <<~RUBY
        context.include_context 'a model'
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(offense_message, subject.first.message)
    end
  end

  context 'when a forbidden method has a send receiver that is not describe or context' do
    let(:source) do
      <<~RUBY
        foo.shared_examples 'a model'
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when shared_examples is called on RSpec' do
    let(:source) do
      <<~RUBY
        RSpec.shared_examples 'a model' do
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(offense_message, subject.first.message)
    end
  end

  context 'when a forbidden method has a non-RSpec constant receiver' do
    let(:source) do
      <<~RUBY
        Helper.shared_examples 'a model'
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when the send is not a forbidden method' do
    let(:source) do
      <<~RUBY
        it 'works' do
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when ForbiddenMethods omits a restricted send name' do
    subject do
      inspect_cop(
        RuboCop::Cop::Munra::NoSharedExamples,
        source,
        'spec/models/foo_spec.rb',
        'ForbiddenMethods' => ['shared_examples']
      )
    end

    let(:source) { "it_behaves_like 'a model'" }

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when ForbiddenMethods adds a method outside the defaults' do
    subject do
      inspect_cop(
        RuboCop::Cop::Munra::NoSharedExamples,
        source,
        'spec/models/foo_spec.rb',
        'ForbiddenMethods' => ['shared_examples', 'reuse_examples']
      )
    end

    let(:source) { "reuse_examples 'a model'" }

    it 'registers an offense for the extra method' do
      assert_equal(1, subject.size)
      assert_equal(offense_message, subject.first.message)
    end
  end
end
