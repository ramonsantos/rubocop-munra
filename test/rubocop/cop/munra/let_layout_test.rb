# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::LetLayout do
  subject { RuboCop::Cop::Munra::LetLayout }

  let(:filename) { 'spec/models/foo_spec.rb' }
  let(:offenses) { inspect_cop(subject, source, filename) }
  let(:messages) { offenses.map(&:message) }

  context 'when a multi-line let follows a single-line let without padding' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          let(:a) { 1 }
          let(:b) do
            2
          end
        end
      RUBY
    end

    it 'registers one padding offense' do
      assert_equal(1, offenses.size)
      assert_equal(
        'Add a blank line before and after multi-line `let` declarations.',
        offenses.first.message
      )
    end
  end

  context 'when single-line lets are separated by a blank line' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          let(:a) { 1 }

          let(:b) { 2 }
        end
      RUBY
    end

    it 'registers a gap offense' do
      assert_equal(['Do not add blank lines between single-line `let` declarations.'], messages)
    end
  end

  context 'when a comment sits between single-line lets' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          let(:a) { 1 }
          # kept with the group
          let(:b) { 2 }
        end
      RUBY
    end

    it 'accepts the group' do
      assert_empty(offenses)
    end
  end

  context 'when a single-line let comes after a padded multi-line let' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          let(:profile) do
            1
          end

          let(:name) { 'Ada' }
        end
      RUBY
    end

    it 'registers an ordering offense' do
      assert_equal(
        ['Single-line `let` declarations must come before multi-line `let` blocks.'],
        messages
      )
    end
  end

  context 'when single-line lets are grouped before padded multi-line lets' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          let(:a) { 1 }
          let(:b) { 2 }

          let(:c) do
            3
          end

          let(:d) do
            4
          end

        end
      RUBY
    end

    it 'accepts the layout' do
      assert_empty(offenses)
    end
  end

  context 'when a multi-line let is missing only the trailing blank line' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          let(:profile) do
            1
          end
          let(:name) { 'Ada' }
        end
      RUBY
    end

    it 'registers padding and ordering offenses' do
      assert_equal(
        [
          'Add a blank line before and after multi-line `let` declarations.',
          'Single-line `let` declarations must come before multi-line `let` blocks.'
        ],
        messages
      )
    end
  end

  context 'when the previous line is a bare do' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          bar \\
          do
            let(:first) do
              1
            end

            let(:second) do
              2
            end

          end
        end
      RUBY
    end

    it 'accepts the multi-line lets' do
      assert_empty(offenses)
    end
  end

  context 'when a multi-line let starts on the first line and ends the file' do
    # No trailing newline: ProcessedSource otherwise appends a blank line, and
    # that line counts as the padding after the block.
    let(:source) { "describe('x') { let(:a) { 1 }; let(:b) do\n  2\nend }" }

    it 'does not require padding outside the file' do
      assert_empty(offenses)
    end
  end

  context 'when let! declarations are separated by a blank line' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          let!(:a) { 1 }

          let!(:b) { 2 }
        end
      RUBY
    end

    it 'registers a gap offense' do
      assert_equal(['Do not add blank lines between single-line `let` declarations.'], messages)
    end
  end

  context 'when the example group has fewer than two lets' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
        end

        RSpec.describe Bar do
          let(:only) { 1 }
        end

        RSpec.describe Baz do
          it('works') { :ok }
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when the block is not an example group' do
    let(:source) do
      <<~RUBY
        items.each do
          let(:a) { 1 }
          let(:b) { 2 }
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when a let block has no begin or end location' do
    let(:delimiter_free_let) do
      parsed = parse_source('let(:name) { 1 }')
      buffer = Parser::Source::Buffer.new('(let)', source: 'let(:name) { 1 }')
      expression = Parser::Source::Range.new(buffer, 0, buffer.source.size)
      location = Parser::Source::Map::Collection.new(nil, nil, expression)
      RuboCop::AST::BlockNode.new(:block, parsed.children, location: location)
    end

    let(:example_group) do
      parsed = parse_source('describe("model") { :body }')
      body = RuboCop::AST::Node.new(:begin, [delimiter_free_let, delimiter_free_let])
      RuboCop::AST::BlockNode.new(
        :block,
        [parsed.children[0], parsed.children[1], body],
        location: parsed.location
      )
    end

    let(:cop) { subject.new(RuboCop::Config.new({}, '/'), nil) }
    let(:processed_source) do
      RuboCop::ProcessedSource.new("describe('model') { }", RUBY_VERSION.to_f)
    end

    it 'does not register an offense' do
      cop.begin_investigation(processed_source)
      cop.on_block(example_group)

      assert_empty(cop.send(:complete_investigation).offenses)
    end
  end

  context 'when several let rules are broken together' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          let(:a) { 1 }

          let(:b) { 2 }
          let(:c) do
            3
          end
          let(:d) { 4 }
        end
      RUBY
    end

    it 'registers each offense' do
      assert_equal(
        [
          'Do not add blank lines between single-line `let` declarations.',
          'Add a blank line before and after multi-line `let` declarations.',
          'Single-line `let` declarations must come before multi-line `let` blocks.'
        ],
        messages
      )
    end
  end
end
