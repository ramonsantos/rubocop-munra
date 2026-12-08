# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoLeadingDot do
  let(:offense_message) { 'Do not split a chained call so the dot and the method name are on different lines.' }
  let(:offenses) { inspect_cop(RuboCop::Cop::Munra::NoLeadingDot, source) }

  context 'when a method chain breaks with a leading dot' do
    let(:source) do
      <<~RUBY
        foo
          .bar
      RUBY
    end

    it 'registers an offense and joins the method onto the receiver' do
      assert_equal(1, offenses.size)
      assert_equal("foo.bar\n", offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a safe-navigation chain breaks with a leading dot' do
    let(:source) do
      <<~RUBY
        foo
          &.bar
      RUBY
    end

    it 'registers an offense and preserves safe navigation' do
      assert_equal(1, offenses.size)
      assert_equal("foo&.bar\n", offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when the chain uses a trailing dot' do
    let(:source) do
      <<~RUBY
        foo.
          bar
      RUBY
    end

    it 'registers an offense and joins the method onto the dot' do
      assert_equal(1, offenses.size)
      assert_equal("foo.bar\n", offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a safe-navigation chain uses a trailing dot' do
    let(:source) do
      <<~RUBY
        foo&.
          bar
      RUBY
    end

    it 'registers an offense and preserves safe navigation' do
      assert_equal(1, offenses.size)
      assert_equal("foo&.bar\n", offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a multiline call keeps the dot on the closing parenthesis' do
    let(:source) do
      <<~RUBY
        articles.includes(
          :author, category: [:parent]
        ).joins(
          :author, :category
        ).order(
          "categories.name ASC, articles.title ASC"
        )
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when a chained call puts the dot at the end of the line' do
    let(:joined) do
      <<~RUBY
        articles.includes(:author, category: [:parent]).joins(:author, :category).order("categories.name ASC, articles.title ASC")
      RUBY
    end

    let(:source) do
      <<~RUBY
        articles.
          includes(:author, category: [:parent]).
          joins(:author, :category).
          order("categories.name ASC, articles.title ASC")
      RUBY
    end

    it 'registers an offense for each split and joins each method onto its dot' do
      assert_equal(3, offenses.size)
      assert_equal(joined, offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a chained call stays on one line' do
    let(:source) do
      <<~RUBY
        articles.includes(:author, category: [:parent]).joins(:author, :category).order("categories.name ASC, articles.title ASC")
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when the next method starts the line after a closing parenthesis' do
    let(:joined) do
      <<~RUBY
        articles.includes(
          :author
        ).joins(
          :author
        )
      RUBY
    end

    let(:source) do
      <<~RUBY
        articles.includes(
          :author
        )
        .joins(
          :author
        )
      RUBY
    end

    it 'joins the method onto the closing parenthesis' do
      assert_equal(1, offenses.size)
      assert_equal(joined, offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a closing parenthesis keeps a trailing dot' do
    let(:joined) do
      <<~RUBY
        articles.includes(
          :author
        ).joins(
          :author
        )
      RUBY
    end

    let(:source) do
      <<~RUBY
        articles.includes(
          :author
        ).
        joins(
          :author
        )
      RUBY
    end

    it 'joins the method onto the dot' do
      assert_equal(1, offenses.size)
      assert_equal(joined, offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when a call is already on one line' do
    let(:source) { "articles.includes(:author).order(:title)\n" }

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when a multiline string contains a leading-dot-looking line' do
    let(:source) do
      <<~RUBY
        text = "
          .not_an_offense
        "
        foo.bar
      RUBY
    end

    it 'registers nothing for the string content' do
      assert_empty(offenses)
    end
  end

  context 'when a comment line looks like a leading dot' do
    let(:source) do
      <<~RUBY
        foo
          # .not_an_offense
          .bar
      RUBY
    end

    it 'registers only the real leading-dot offense and keeps the comment' do
      assert_equal(1, offenses.size)
      assert_nil(offenses.first.corrector)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when the split call is the receiver of a same-line call' do
    let(:source) do
      <<~RUBY
        foo.
          bar.baz
      RUBY
    end

    it 'joins the split call and leaves the same-line call' do
      assert_equal(1, offenses.size)
      assert_equal("foo.bar.baz\n", offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when the split call is an argument' do
    let(:source) do
      <<~RUBY
        list << foo.
          bar
      RUBY
    end

    it 'joins the argument call' do
      assert_equal(1, offenses.size)
      assert_equal("list << foo.bar\n", offenses.first.corrector.rewrite)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when the split call is inside a method' do
    let(:source) do
      <<~RUBY
        def demo
          foo.
            bar
        end
      RUBY
    end

    it 'joins the call inside the method' do
      assert_equal("def demo\n  foo.bar\nend\n", offenses.first.corrector.rewrite)
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end
end
