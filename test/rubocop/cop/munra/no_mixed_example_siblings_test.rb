# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoMixedExampleSiblings do
  let(:cop_class) { RuboCop::Cop::Munra::NoMixedExampleSiblings }
  let(:filename) { 'spec/jobs/foo_job_spec.rb' }
  let(:offenses) { inspect_cop(cop_class, source, filename) }

  let(:offense_message) do
    'Do not place `it` / `specify` as a sibling of `context` / `describe`. Wrap the example in a `context`.'
  end

  context 'when an it is a sibling of a nested context' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooJob do
          context 'when success' do
            it 'performs the job' do
            end

            context 'when broadcasting feedback' do
              it 'broadcasts a toast' do
              end
            end
          end
        end
      RUBY
    end

    it 'registers an offense on the sibling example' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a specify is a sibling of a nested describe' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooJob do
          specify 'performs the job' do
          end

          describe 'broadcasting' do
            it 'broadcasts a toast' do
            end
          end
        end
      RUBY
    end

    it 'registers an offense on the sibling example' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when multiple examples sit beside a nested group' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooJob do
          it 'one' do
          end

          it 'two' do
          end

          context 'when nested' do
            it 'nested' do
            end
          end
        end
      RUBY
    end

    it 'registers an offense for each sibling example' do
      assert_equal(2, offenses.size)
    end
  end

  context 'when every example is wrapped in its own context' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooJob do
          context 'when success' do
            context 'when performing the job' do
              it 'performs the job' do
              end
            end

            context 'when broadcasting feedback' do
              it 'broadcasts a toast' do
              end
            end
          end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(offenses)
    end
  end

  context 'when a group has only examples and no nested groups' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooJob do
          context 'when success' do
            it 'performs the job' do
            end

            it 'broadcasts a toast' do
            end
          end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(offenses)
    end
  end

  context 'when a group has only nested groups and no examples' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooJob do
          context 'when success' do
            context 'when performing the job' do
              it 'performs the job' do
              end
            end
          end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(offenses)
    end
  end
end
