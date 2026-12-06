# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::OneExamplePerContext do
  let(:cop_class) { RuboCop::Cop::Munra::OneExamplePerContext }
  let(:filename) { 'spec/models/foo_spec.rb' }
  let(:offense_message) { 'Only one `it` / `specify` is allowed per `describe` / `context`.' }
  let(:offenses) { inspect_cop(cop_class, source, filename) }

  context 'when a context has more than one it' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          context 'when foo' do
            it 'does one thing' do
            end

            it 'does another thing' do
            end
          end
        end
      RUBY
    end

    it 'registers an offense on the second example' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a focused group has more than one focused example' do
    let(:source) do
      <<~RUBY
        RSpec.fdescribe Foo do
          fcontext 'when foo' do
            fit 'does one thing' do
            end

            fit 'does another thing' do
            end
          end
        end
      RUBY
    end

    it 'registers an offense on the second example' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a context has more than one specify' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          context 'when foo' do
            specify 'does one thing' do
            end

            specify 'does another thing' do
            end
          end
        end
      RUBY
    end

    it 'registers an offense on the second example' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when each example is wrapped in its own context' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          context 'when foo' do
            context 'when doing one thing' do
              it 'does one thing' do
              end
            end

            context 'when doing another thing' do
              it 'does another thing' do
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

  context 'when a context has a single it' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          context 'when foo' do
            it 'does one thing' do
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
