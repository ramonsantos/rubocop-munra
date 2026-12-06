# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::PolicyBlankDeny do
  subject { inspect_cop(RuboCop::Cop::Munra::PolicyBlankDeny, source, filename, cop_config) }

  let(:cop_config) { {} }
  let(:filename) { 'app/policies/admin/foo_policy.rb' }

  let(:default_message) do
    'Do not `return true` when `account_id` or `employee_id` is blank; blank must deny access.'
  end

  context 'when return true follows account_id.blank?' do
    let(:source) do
      <<~RUBY
        class Admin::FooPolicy < Admin::ApplicationPolicy
          def show?
            return true if record.account_id.blank?

            same_account?
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(default_message, subject.first.message)
    end
  end

  context 'when return true is the sole statement in a block if' do
    let(:source) do
      <<~RUBY
        def show?
          if record.account_id.blank?
            return true
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(default_message, subject.first.message)
    end
  end

  context 'when return true shares a block if body with another statement' do
    let(:source) do
      <<~RUBY
        def show?
          if record.account_id.blank?
            log_blank
            return true
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(default_message, subject.first.message)
    end
  end

  context 'when return true is in the else branch of a blank guard' do
    let(:source) do
      <<~RUBY
        def show?
          if record.account_id.blank?
            deny
          else
            log_ok
            return true
          end
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when return true is inside an explicit begin under a blank guard' do
    let(:source) do
      <<~RUBY
        def show?
          if record.account_id.blank?
            begin
              return true
            end
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(default_message, subject.first.message)
    end
  end

  context 'when return true follows employee_id.nil?' do
    let(:source) do
      <<~RUBY
        def show?
          return true if record.employee_id.nil?
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(default_message, subject.first.message)
    end
  end

  context 'when return true uses a safe-navigation blank attribute' do
    let(:source) do
      <<~RUBY
        def show?
          return true if record&.account_id.blank?
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when return true uses safe-navigation on the blank predicate' do
    let(:source) do
      <<~RUBY
        def show?
          return true if record.account_id&.blank?
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(default_message, subject.first.message)
    end
  end

  context 'when return true uses unless with present?' do
    let(:source) do
      <<~RUBY
        def show?
          return true unless record.account_id.present?
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when return true uses unless with bang blank?' do
    let(:source) do
      <<~RUBY
        def show?
          return true unless !record.employee_id.blank?
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when the blank guard is joined with or' do
    let(:source) do
      <<~RUBY
        def show?
          return true if record.account_id.blank? || admin?
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when the blank guard is joined with and' do
    let(:source) do
      <<~RUBY
        def show?
          return true if admin? && record.employee_id.blank?
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when the blank guard is wrapped in begin' do
    let(:source) do
      <<~RUBY
        def show?
          return true if (record.account_id.blank?)
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when BlankAttributes is overridden' do
    let(:cop_config) { { 'BlankAttributes' => ['org_id'] } }
    let(:expected_message) { 'Do not `return true` when `org_id` is blank; blank must deny access.' }

    let(:source) do
      <<~RUBY
        def show?
          return true if record.org_id.blank?
        end
      RUBY
    end

    it 'registers an offense for the configured attribute' do
      assert_equal(1, subject.size)
      assert_equal(expected_message, subject.first.message)
    end
  end

  context 'when return does not yield true' do
    let(:source) do
      <<~RUBY
        def show?
          return false if record.account_id.blank?
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when return has no value' do
    let(:source) do
      <<~RUBY
        def show?
          return if record.account_id.blank?
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when return true has no blank-attribute guard' do
    let(:source) do
      <<~RUBY
        def show?
          return true if same_account?
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when return true is not inside an if' do
    let(:source) do
      <<~RUBY
        def show?
          return true
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when return true uses a non-configured blank attribute' do
    let(:source) do
      <<~RUBY
        def show?
          return true if record.other_id.blank?
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when return true uses blank? without an attribute receiver' do
    let(:source) do
      <<~RUBY
        def show?
          return true if record.blank?
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when return true uses unless with a non-present condition' do
    let(:source) do
      <<~RUBY
        def show?
          return true unless admin?
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when return true uses unless with bang on a non-blank receiver' do
    let(:source) do
      <<~RUBY
        def show?
          return true unless !admin?
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when the condition is not a send and or begin' do
    let(:source) do
      <<~RUBY
        def show?
          return true if @flag
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when return true is the true branch of a ternary' do
    let(:source) do
      <<~RUBY
        def show?
          record.account_id.blank? ? (return true) : false
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when blank? is called without a receiver' do
    let(:source) do
      <<~RUBY
        def show?
          return true if blank?
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(subject)
    end
  end

  context 'when private helpers receive nodes that cannot match' do
    subject { RuboCop::Cop::Munra::PolicyBlankDeny.new(RuboCop::Config.new({}, '/'), nil) }

    let(:ivar) { parse_source('@flag') }
    let(:ternary_return) do
      RuboCop::ProcessedSource.new('def f; x ? return : y; end', 3.2).ast.each_node(:return).first
    end
    let(:orphan_return) { RuboCop::AST::Node.new(:return, [parse_source('true')]) }

    let(:return_with_nil_condition) do
      holder = Object.new
      if_node = Object.new
      if_node.define_singleton_method(:if_type?) { true }
      if_node.define_singleton_method(:if?) { true }
      if_node.define_singleton_method(:unless?) { false }
      if_node.define_singleton_method(:condition) { nil }
      if_node.define_singleton_method(:if_branch) { holder }
      holder.define_singleton_method(:parent) { if_node }
      holder
    end

    let(:begin_without_if_parent) do
      holder = Object.new
      begin_node = Object.new
      begin_node.define_singleton_method(:begin_type?) { true }
      begin_node.define_singleton_method(:kwbegin_type?) { false }
      begin_node.define_singleton_method(:if_type?) { false }
      begin_node.define_singleton_method(:parent) { nil }
      holder.define_singleton_method(:parent) { begin_node }
      holder
    end

    it 'rejects nil, non-send, ternary, and unmatched guards' do
      assert_equal(false, subject.send(:blank_attribute_receiver?, nil))
      assert_equal(false, subject.send(:blank_id_guard?, orphan_return))
      assert_equal(false, subject.send(:blank_id_guard?, return_with_nil_condition))
      assert_equal(false, subject.send(:blank_id_guard?, ternary_return))
      assert_equal(false, subject.send(:begin_body?, nil))
      assert_equal(false, subject.send(:id_blank_predicate?, nil))
      assert_equal(false, subject.send(:id_blank_predicate?, ivar))
      assert_equal(false, subject.send(:id_present_predicate?, nil))
      assert_equal(false, subject.send(:id_present_predicate?, ivar))
      assert_equal(false, subject.send(:if_guard?, nil))
      assert_nil(subject.send(:guard_if_for, orphan_return))
      assert_nil(subject.send(:guard_if_for, begin_without_if_parent))
    end
  end
end
