# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::SuccessErrorSiblings do
  let(:cop_class) { RuboCop::Cop::Munra::SuccessErrorSiblings }
  let(:filename) { 'spec/services/foo_service_spec.rb' }
  let(:offense_message) { 'Sibling `context` blocks must be `when success` or `when error` only.' }
  let(:offenses) { inspect_cop(cop_class, source, filename) }

  context 'when a restricted sibling context uses another name' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          describe '.call' do
            context 'when success' do
              it 'works' do
              end
            end

            context 'when validation fails' do
              it 'fails' do
              end
            end
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when siblings are only when success and when error' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          describe '.call' do
            context 'when success' do
              it 'works' do
              end
            end

            context 'when error' do
              it 'fails' do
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

  context 'when no success or error sibling is present' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          context 'when logged in' do
            it 'works' do
            end
          end

          context 'when logged out' do
            it 'works' do
            end
          end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(offenses)
    end
  end

  context 'when a restricted group also has non-context children' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          describe '.call' do
            include SharedExamples
            let(:input) { {} }

            context 'when success' do
              it 'works' do
              end
            end

            it 'documents the call' do
            end

            context 'when unexpected' do
              it 'fails' do
              end
            end
          end
        end
      RUBY
    end

    it 'registers an offense only on the invalid context' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a sibling context has no description argument' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          describe '.call' do
            context 'when success' do
              it 'works' do
              end
            end

            context do
              it 'fails' do
              end
            end
          end
        end
      RUBY
    end

    it 'ignores the unnamed sibling' do
      assert_empty(offenses)
    end
  end

  context 'when a sibling context uses an interpolated description' do
    let(:source) do
      <<~'RUBY'
        RSpec.describe FooService do
          describe '.call' do
            context 'when success' do
              it 'works' do
              end
            end

            context "when #{name} fails" do
              it 'fails' do
              end
            end
          end
        end
      RUBY
    end

    it 'ignores the non-literal sibling' do
      assert_empty(offenses)
    end
  end

  context 'when the file has a non-example-group block' do
    let(:source) do
      <<~RUBY
        helper do
          true
        end

        RSpec.describe FooService do
          context 'when success' do
            it 'works' do
            end
          end

          context 'when error' do
            it 'fails' do
            end
          end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(offenses)
    end
  end

  context 'when a restricted group includes a context with a receiver' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          describe '.call' do
            context 'when success' do
              it 'works' do
              end
            end

            helper.context 'when validation fails' do
              it 'fails' do
              end
            end
          end
        end
      RUBY
    end

    it 'ignores the context with a receiver' do
      assert_empty(offenses)
    end
  end

  context 'when classifying a synthetic block without a send node' do
    let(:cop) { RuboCop::Cop::Munra::SuccessErrorSiblings.new(RuboCop::Config.new) }

    it 'rejects the block' do
      def cop.expose_context_block?(node) = context_block?(node)

      refute(cop.expose_context_block?(block_without_send))
    end
  end
end
