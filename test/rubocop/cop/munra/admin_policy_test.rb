# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::AdminPolicy do
  subject { inspect_cop(RuboCop::Cop::Munra::AdminPolicy, source, filename, cop_config) }

  let(:filename) { 'app/policies/admin/foo_policy.rb' }
  let(:cop_config) { {} }

  context 'when an admin policy omits the expected superclass' do
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(
        format(
          RuboCop::Cop::Munra::AdminPolicy::MSG_SUPER,
          superclass: 'Admin::ApplicationPolicy'
        ),
        subject.first.message
      )
    end
  end

  context 'when an admin policy inherits a non-const parent' do
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < factory.policy_base
        end
      RUBY
    end

    it 'registers a superclass offense' do
      assert_equal(1, subject.size)
      assert_equal(
        format(
          RuboCop::Cop::Munra::AdminPolicy::MSG_SUPER,
          superclass: 'Admin::ApplicationPolicy'
        ),
        subject.first.message
      )
    end
  end

  context 'when an admin policy inherits the wrong superclass' do
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < ApplicationPolicy
        end
      RUBY
    end

    it 'registers a superclass offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when an admin policy inherits the expected superclass' do
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < Admin::ApplicationPolicy
          def show?
            true
          end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when a non-admin policy class is present' do
    let(:source) do
      <<~RUBY
        class UserPolicy
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when ExpectedSuperclass is overridden' do
    let(:cop_config) { { 'ExpectedSuperclass' => 'Admin::BasePolicy' } }
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < Admin::BasePolicy
        end
      RUBY
    end

    it 'accepts the configured superclass' do
      assert_empty(subject)
    end
  end

  context 'when a forbidden method is redefined' do
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < Admin::ApplicationPolicy
          def new?
            true
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(
        format(RuboCop::Cop::Munra::AdminPolicy::MSG_FORBIDDEN_METHOD, method: :new?),
        subject.first.message
      )
    end
  end

  context 'when ForbiddenMethods is overridden' do
    let(:cop_config) { { 'ForbiddenMethods' => ['custom?'] } }
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < Admin::ApplicationPolicy
          def custom?
            true
          end

          def new?
            true
          end
        end
      RUBY
    end

    it 'only flags the configured forbidden methods' do
      assert_equal(1, subject.size)
      assert_equal(
        format(RuboCop::Cop::Munra::AdminPolicy::MSG_FORBIDDEN_METHOD, method: :custom?),
        subject.first.message
      )
    end
  end

  context 'when resolve is defined outside AllowedResolveFiles' do
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < Admin::ApplicationPolicy
          def resolve
            scope.all
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(RuboCop::Cop::Munra::AdminPolicy::MSG_RESOLVE, subject.first.message)
    end
  end

  context 'when resolve is defined in an AllowedResolveFiles entry' do
    let(:cop_config) { { 'AllowedResolveFiles' => ['foo_policy.rb'] } }
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < Admin::ApplicationPolicy
          def resolve
            scope.all
          end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when the class is not an admin policy' do
    let(:source) do
      <<~RUBY
        class Admin::FooService
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when the class is an ApplicationPolicy' do
    let(:source) do
      <<~RUBY
        class Admin::ApplicationPolicy
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end
end
