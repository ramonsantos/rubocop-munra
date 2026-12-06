# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NamedSubjectLayout do
  let(:cop_class) { RuboCop::Cop::Munra::NamedSubjectLayout }
  let(:filename) { 'spec/services/foo_service_spec.rb' }
  let(:first_message) { '`subject` must be the first declaration in the example group.' }
  let(:messages) { offenses.map(&:message) }
  let(:named_message) { 'Use a named `subject(:name)` instead of an anonymous `subject`.' }
  let(:offenses) { inspect_cop(cop_class, source, filename) }
  let(:repeat_result_message) { 'Use the named subject `result` in the expectation instead of repeating its body.' }

  context 'when subject is not the first declaration' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          describe '.call' do
            let(:name) { 'x' }
            subject(:result) { described_class.call(name:) }

            it 'works' do
              expect(result).to be(true)
            end
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(first_message, offenses.first.message)
    end
  end

  context 'when subject is anonymous' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject { described_class.call }

          it 'works' do
            expect(subject).to be(true)
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(named_message, offenses.first.message)
    end
  end

  context 'when expect repeats the subject body' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result) { described_class.call(name: 'x') }

          it 'works' do
            expect(described_class.call(name: 'x')).to be(true)
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(repeat_result_message, offenses.first.message)
    end
  end

  context 'when a named subject is first and expectations use the name' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result) { described_class.call(name: 'x') }
          subject!(:other) { described_class.perform_now }

          it 'works' do
            expect(result).to be(true)
          end
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when the group has no subject' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          let(:name) { 'x' }

          it 'works' do
            expect(name).to eq('x')
          end
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when a named subject is not first and a later subject is anonymous' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          let(:name) { 'x' }
          subject(:result) { described_class.call }
          subject { described_class.perform_now }
        end
      RUBY
    end

    it 'registers both offenses' do
      assert_equal([named_message, first_message], messages)
    end
  end

  context 'when a later subject is anonymous' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result) { described_class.call }
          subject { described_class.perform_now }
        end
      RUBY
    end

    it 'registers an offense for the anonymous subject' do
      assert_equal([named_message], messages)
    end
  end

  context 'when subject! is anonymous' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject! { described_class.call }
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal([named_message], messages)
    end
  end

  context 'when the subject name is not a symbol' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject('result') { described_class.call }
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal([named_message], messages)
    end
  end

  context 'when subject is a bare send' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal([named_message], messages)
    end
  end

  context 'when a named subject has no body' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result)

          it 'works' do
            expect(described_class.call).to be(true)
          end
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when another statement precedes a named subject' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          name = 'x'
          helper
          helper.subject(:skipped) { described_class.call }
          subject(:result) { described_class.call }
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal([first_message], messages)
    end
  end

  context 'when a safe-navigation call looks like subject' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          helper&.subject { described_class.call }
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when an anonymous subject body is repeated in expect' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject { described_class.call }

          it 'works' do
            expect(described_class.call).to be(true)
          end
        end
      RUBY
    end

    it 'does not treat the anonymous subject as a name to reuse' do
      assert_equal([named_message], messages)
    end
  end

  context 'when the same call is evaluated more than once' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result) { described_class.call }

          it 'works' do
            expect(described_class.call).to eq(described_class.call)
          end
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when whitespace in the repeated call differs' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result) { described_class.call(name: 'x') }

          it 'works' do
            expect(described_class.call(name:  'x')).to be(true)
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal([repeat_result_message], messages)
    end
  end

  context 'when expect uses a block whose body repeats the subject' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result) { described_class.call }

          it 'works' do
            expect { described_class.call }.to be(true)
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal([repeat_result_message], messages)
    end
  end

  context 'when the block repeats the subject more than once' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result) { described_class.call }

          it 'works' do
            expect { described_class.call }.to eq(described_class.call)
          end
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when expectations are not a repeated subject body' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result) { described_class.call }

          it 'uses the name or a different call' do
            expect(result).to be(true)
            expect(1).to be(true)
            expect { 1 }.to be(true)
          end

          specify 'uses other expectation shapes' do
            expect { }.to raise_error(StandardError)
            expect.to be(true)
            helper.expect(described_class.call).to be(true)
          end
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when the expectation is a different actionable call' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result) { described_class.call }

          example 'checks other calls' do
            expect(described_class.perform_now).to be(true)
            expect(described_class.perform_later).to be(true)
            expect(job.perform_now).to be(true)
            expect(User.call).to be(true)
            expect(other.call).to be(true)
            expect(call).to be(true)
            expect(Foo.described_class.call).to be(true)
            expect(get(:index)).to be(true)
            expect(helper).to be(true)
          end

          it { expect(1) }
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when an HTTP request is repeated in expect' do
    let(:expected_messages) do
      [
        'Use the named subject `gotten` in the expectation instead of repeating its body.',
        'Use the named subject `posted` in the expectation instead of repeating its body.',
        'Use the named subject `put_request` in the expectation instead of repeating its body.',
        'Use the named subject `patched` in the expectation instead of repeating its body.',
        'Use the named subject `deleted` in the expectation instead of repeating its body.'
      ]
    end

    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:gotten) { get(:index) }
          subject(:posted) { post(:create) }
          subject(:put_request) { put(:update) }
          subject(:patched) { patch(:update) }
          subject(:deleted) { delete(:destroy) }

          it 'repeats each request' do
            expect(get(:index)).to be_successful
            expect(post(:create)).to be_successful
            expect(put(:update)).to be_successful
            expect(patch(:update)).to be_successful
            expect(delete(:destroy)).to be_successful
          end
        end
      RUBY
    end

    it 'registers an offense for each request' do
      assert_equal(expected_messages, messages)
    end
  end

  context 'when a constant call is repeated in expect' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject(:result) { User.call }

          it 'works' do
            expect(User.call).to be(true)
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal([repeat_result_message], messages)
    end
  end

  context 'when nested groups declare subjects' do
    let(:source) do
      <<~RUBY
        RSpec.describe FooService do
          subject { described_class.perform_now }

          context 'when ready' do
            subject(:result) { described_class.call }

            it 'works' do
              expect(described_class.call).to be(true)
            end
          end
        end
      RUBY
    end

    it 'names the outer subject and reuses the inner one' do
      assert_equal([named_message, repeat_result_message], messages)
    end
  end

  context 'when a non-group block wraps the example group' do
    let(:source) do
      <<~RUBY
        notifier do
          RSpec.describe FooService do
            subject(:result) { described_class.call }

            it 'works' do
              expect(described_class.call).to be(true)
            end
          end
        end
      RUBY
    end

    it 'still flags the repeated subject' do
      assert_equal([repeat_result_message], messages)
    end
  end

  context 'when an example is outside an example group' do
    let(:source) do
      <<~RUBY
        it 'works' do
          expect(described_class.call).to be(true)
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end
end
