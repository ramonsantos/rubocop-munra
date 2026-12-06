# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::ServiceObject do
  subject { inspect_cop(RuboCop::Cop::Munra::ServiceObject, source, filename, cop_config) }

  let(:call_public_message) { '`call` must be declared below `private`.' }
  let(:cop_config) { {} }
  let(:filename) { 'app/services/foo_service.rb' }
  let(:self_call_message) { 'Do not redefine `self.call`; use `ApplicationService.call`.' }
  let(:superclass_message) { 'Service must inherit from `ApplicationService`.' }

  context 'when a Service class omits the expected superclass' do
    let(:source) do
      <<~RUBY
        class FooService
        end
      RUBY
    end

    it 'registers a superclass offense' do
      assert_equal(1, subject.size)
      assert_equal(superclass_message, subject.first.message)
    end
  end

  context 'when a Service class inherits a non-const parent' do
    let(:source) do
      <<~RUBY
        class FooService < factory.service_base
        end
      RUBY
    end

    it 'registers a superclass offense' do
      assert_equal(1, subject.size)
      assert_equal(superclass_message, subject.first.message)
    end
  end

  context 'when a Service class inherits the wrong superclass' do
    let(:source) do
      <<~RUBY
        class FooService < OtherService
        end
      RUBY
    end

    it 'registers a superclass offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when a Service class inherits the expected superclass' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          private

          def call; end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when ExpectedSuperclass includes a namespace' do
    let(:cop_config) { { 'ExpectedSuperclass' => 'App::ApplicationService' } }
    let(:source) do
      <<~RUBY
        class FooService < App::ApplicationService
          private

          def call; end
        end
      RUBY
    end

    it 'accepts a matching qualified superclass' do
      assert_empty(subject)
    end
  end

  context 'when ExpectedSuperclass is a short name override' do
    let(:cop_config) { { 'ExpectedSuperclass' => 'BaseService' } }
    let(:source) do
      <<~RUBY
        class FooService < BaseService
          private

          def call; end
        end
      RUBY
    end

    it 'accepts the configured superclass' do
      assert_empty(subject)
    end
  end

  context 'when a class name does not end with the expected suffix' do
    let(:source) do
      <<~RUBY
        class FooWorker
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when ExpectedSuffix is overridden' do
    let(:cop_config) { { 'ExpectedSuffix' => 'Operation' } }
    let(:source) do
      <<~RUBY
        class FooOperation
        end
      RUBY
    end

    it 'registers a superclass offense for the configured suffix' do
      assert_equal(1, subject.size)
      assert_equal(superclass_message, subject.first.message)
    end
  end

  context 'when self.call is redefined' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          def self.call(*)
            new.call
          end

          private

          def call; end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(self_call_message, subject.first.message)
    end
  end

  context 'when a non-call singleton method is defined' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          def self.build
            new
          end

          private

          def call; end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when call is public' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          def call; end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(call_public_message, subject.first.message)
    end
  end

  context 'when call is public after a private keyword with arguments' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          private :other

          def call; end
        end
      RUBY
    end

    it 'registers a public call offense' do
      assert_equal(1, subject.size)
      assert_equal(call_public_message, subject.first.message)
    end
  end

  context 'when call is absent' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          def other; end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when call is marked private with private :call' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          def call; end
          private :call
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when call is declared as private def call' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          private def call; end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when RequirePrivateCall is false' do
    let(:cop_config) { { 'RequirePrivateCall' => false } }
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          def call; end
        end
      RUBY
    end

    it 'allows a public call' do
      assert_empty(subject)
    end
  end

  context 'when call is public again after a private section' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          private

          def other; end

          public

          def call; end
        end
      RUBY
    end

    it 'registers a public call offense' do
      assert_equal(1, subject.size)
      assert_equal(call_public_message, subject.first.message)
    end
  end

  context 'when call is protected after a private section' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          private

          def other; end

          protected

          def call; end
        end
      RUBY
    end

    it 'registers a public call offense' do
      assert_equal(1, subject.size)
      assert_equal(call_public_message, subject.first.message)
    end
  end

  context 'when a no-arg send sits between private and call' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
          private

          raise

          def call; end
        end
      RUBY
    end

    it 'keeps call private' do
      assert_empty(subject)
    end
  end

  context 'when the class is the expected service base' do
    let(:filename) { 'app/services/application_service.rb' }

    let(:source) do
      <<~RUBY
        class ApplicationService
          def call; end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when the class body is empty' do
    let(:source) do
      <<~RUBY
        class FooService < ApplicationService
        end
      RUBY
    end

    it 'registers no call visibility offense' do
      assert_empty(subject)
    end
  end
end
