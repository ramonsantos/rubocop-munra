# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::SingleLineBoolean do
  let(:offense_message) { 'Keep a boolean expression on a single line.' }
  let(:offenses) { inspect_cop(RuboCop::Cop::Munra::SingleLineBoolean, source) }

  context 'when a compound boolean uses hanging operands' do
    let(:joined) do
      <<~RUBY.chomp
        article.respond_to?(:published?) && !article.published? && (!article.respond_to?(:archived?) || !article.archived?)
      RUBY
    end

    let(:source) do
      <<~RUBY
        article.respond_to?(:published?) &&
          !article.published? &&
          (!article.respond_to?(:archived?) || !article.archived?)
      RUBY
    end

    it 'registers an offense and joins the expression onto one line' do
      assert_equal(2, offenses.size)
      assert_equal("#{joined}\n", offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a predicate method splits a compound boolean' do
    let(:joined) do
      <<~RUBY.chomp
        def unpublished?
          article.respond_to?(:published?) && !article.published? && (!article.respond_to?(:archived?) || !article.archived?)
        end
      RUBY
    end

    let(:source) do
      <<~RUBY
        def unpublished?
          article.respond_to?(:published?) &&
            !article.published? &&
            (!article.respond_to?(:archived?) || !article.archived?)
        end
      RUBY
    end

    it 'registers an offense and joins only the boolean inside the method' do
      assert_equal(2, offenses.size)
      assert_equal("#{joined}\n", offenses.first.corrector.rewrite)
    end
  end

  context 'when a compound boolean stays on one line' do
    let(:source) do
      <<~RUBY
        article.published? && article.visible?
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when a multiline call keeps the operator on the operand line' do
    let(:source) do
      <<~RUBY
        article.categories.where(
          published: true
        ) && article.visible?
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when an inner split operand has no autocorrect on its own offense' do
    let(:source) do
      <<~RUBY
        article.published? &&
          article.visible?
      RUBY
    end

    it 'registers one offense with a corrector on the root node' do
      assert_equal(1, offenses.size)
      assert_equal("article.published? && article.visible?\n", offenses.first.corrector.rewrite)
    end
  end

  context 'when logical or splits operands across lines' do
    let(:source) do
      <<~RUBY
        article.draft? ||
          article.pending_review?
      RUBY
    end

    it 'registers an offense and joins the expression' do
      assert_equal(1, offenses.size)
      assert_equal("article.draft? || article.pending_review?\n", offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a non-root split node is visited' do
    let(:source) do
      <<~RUBY
        article.published? &&
          article.visible? &&
          article.featured?
      RUBY
    end

    it 'registers an offense without a corrector for the inner split' do
      assert_equal(2, offenses.size)
      assert_nil(offenses.last.corrector)
    end
  end

  context 'when a comment sits between split operands' do
    let(:source) do
      <<~RUBY
        article.published? && # legacy check
          article.visible?
      RUBY
    end

    it 'registers an offense without a corrector' do
      assert_equal(1, offenses.size)
      assert_nil(offenses.first.corrector)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when keyword and splits operands' do
    let(:source) do
      <<~RUBY
        article.published? and
          article.visible?
      RUBY
    end

    it 'registers an offense and joins the expression' do
      assert_equal(1, offenses.size)
      assert_equal("article.published? and article.visible?\n", offenses.first.corrector.rewrite)
    end
  end

  context 'when a line continuation puts the operator on the next line' do
    let(:source) do
      "article.published? \\\n  && article.visible?\n"
    end

    it 'registers an offense and joins the expression' do
      assert_equal(1, offenses.size)
      assert_equal("article.published? && article.visible?\n", offenses.first.corrector.rewrite)
    end
  end

  context 'when only the right operand is split' do
    let(:joined) do
      <<~RUBY.chomp
        (article.categories
          .where(published: true)
        ) && article.visible?
      RUBY
    end

    let(:source) do
      <<~RUBY
        (article.categories
          .where(published: true)
        ) &&
        article.visible?
      RUBY
    end

    it 'registers an offense and joins onto one line' do
      assert_equal(1, offenses.size)
      assert_equal("#{joined}\n", offenses.first.corrector.rewrite)
    end
  end

  context 'when only the outer operator splits a single-line inner group' do
    let(:source) do
      <<~RUBY
        article.published? && article.visible? &&
          article.featured?
      RUBY
    end

    it 'registers an offense and joins the outer operands' do
      assert_equal(1, offenses.size)
      assert_equal(
        "article.published? && article.visible? && article.featured?\n",
        offenses.first.corrector.rewrite
      )
    end
  end

  context 'when an inner boolean group stays on one line' do
    let(:source) do
      <<~RUBY
        article.published? &&
          article.visible? && article.featured?
      RUBY
    end

    it 'registers one offense and joins the split operands' do
      assert_equal(1, offenses.size)
      assert_equal(
        "article.published? && article.visible? && article.featured?\n",
        offenses.first.corrector.rewrite
      )
    end
  end
end
