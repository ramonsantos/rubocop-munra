# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::NoSpecMethod do
  let(:offense_message) { 'Do not define methods in spec files; use `let` and helpers.' }
  let(:offenses) { inspect_cop(RuboCop::Cop::Munra::NoSpecMethod, source, filename) }
  let(:filename) { 'spec/models/foo_spec.rb' }

  context 'when the spec defines an instance method' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          def helper
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when the spec defines a singleton method' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          def self.helper
          end
        end
      RUBY
    end

    it 'registers an offense' do
      assert_equal(1, offenses.size)
      assert_equal(offense_message, offenses.first.message)
    end
  end

  context 'when the spec uses let' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          let(:user) { build_user }
        end
      RUBY
    end

    it 'registers nothing' do
      assert_empty(offenses)
    end
  end

  context 'when defaults Include lists only spec paths' do
    let(:includes) do
      YAML.safe_load_file(
        RuboCop::Munra::Plugin.new.rules(nil).value,
        permitted_classes: [],
        aliases: true
      ).dig('Munra/NoSpecMethod', 'Include')
    end

    it 'includes spec globs and not app paths' do
      assert_equal(['**/spec/**/*.rb'], includes)
    end
  end
end
