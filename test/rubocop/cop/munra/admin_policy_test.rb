# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::AdminPolicy do
  subject { inspect_cop(RuboCop::Cop::Munra::AdminPolicy, source, filename, cop_config) }

  let(:cop_config) { {} }
  let(:filename) { 'app/policies/admin/foo_policy.rb' }
  let(:custom_method_message) { 'Do not redefine `custom?` in admin policies.' }
  let(:edit_method_message) { 'Do not redefine `edit?` in admin policies.' }
  let(:new_method_message) { 'Do not redefine `new?` in admin policies.' }
  let(:resolve_message) { 'Define custom `resolve` only in `AllowedResolveFiles`.' }
  let(:superclass_message) { 'Admin policies must inherit from `Admin::ApplicationPolicy`.' }

  context 'when an admin policy omits the expected superclass' do
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(superclass_message, subject.first.message)
    end
  end

  context 'when an admin policy is nested under module Admin without a superclass' do
    let(:source) do
      <<~RUBY
        module Admin
          class FooPolicy
          end
        end
      RUBY
    end

    it 'registers a superclass offense' do
      assert_equal(1, subject.size)
      assert_equal(superclass_message, subject.first.message)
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
      assert_equal(superclass_message, subject.first.message)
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

  context 'when an admin policy is nested under module Admin with a short superclass' do
    let(:source) do
      <<~RUBY
        module Admin
          class FooPolicy < ApplicationPolicy
            def show?
              true
            end
          end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when a nested admin policy redefines a forbidden method' do
    let(:source) do
      <<~RUBY
        module Admin
          class FooPolicy < ApplicationPolicy
            def new?
              true
            end
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(new_method_message, subject.first.message)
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

  context 'when ExpectedSuperclass has no namespace' do
    let(:cop_config) { { 'ExpectedSuperclass' => 'ApplicationPolicy' } }
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < OtherPolicy
        end
      RUBY
    end

    it 'registers a superclass offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when the superclass short name does not match the expected base' do
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < OtherPolicy
        end
      RUBY
    end

    it 'registers a superclass offense' do
      assert_equal(1, subject.size)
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
      assert_equal(new_method_message, subject.first.message)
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
      assert_equal(custom_method_message, subject.first.message)
    end
  end

  context 'when gem defaults are loaded for ForbiddenMethods' do
    subject do
      inspect_cop_with_defaults(
        RuboCop::Cop::Munra::AdminPolicy,
        source,
        filename
      )
    end

    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < Admin::ApplicationPolicy
          def secretary?
            true
          end

          def edit?
            true
          end
        end
      RUBY
    end

    it 'only flags methods listed in config/default.yml' do
      assert_equal(1, subject.size)
      assert_equal(edit_method_message, subject.first.message)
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
      assert_equal(resolve_message, subject.first.message)
    end
  end

  context 'when resolve is defined in an AllowedResolveFiles path entry' do
    let(:cop_config) { { 'AllowedResolveFiles' => ['app/policies/admin/foo_policy.rb'] } }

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

  context 'when the inspected file path is absolute and AllowedResolveFiles is relative' do
    let(:filename) { File.expand_path('app/policies/admin/foo_policy.rb') }
    let(:cop_config) { { 'AllowedResolveFiles' => ['app/policies/admin/foo_policy.rb'] } }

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

  context 'when AllowedResolveFiles lists only a basename' do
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

    it 'still registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(resolve_message, subject.first.message)
    end
  end

  context 'when AllowedResolveFiles lists a different directory with the same basename' do
    let(:filename) { 'app/policies/admin/foo_policy.rb' }
    let(:cop_config) { { 'AllowedResolveFiles' => ['app/policies/other/foo_policy.rb'] } }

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
      assert_equal(resolve_message, subject.first.message)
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

  context 'when ApplicationPolicy is nested under module Admin' do
    let(:source) do
      <<~RUBY
        module Admin
          class ApplicationPolicy
          end
        end
      RUBY
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end
end
