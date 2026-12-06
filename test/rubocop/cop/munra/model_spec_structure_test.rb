# frozen_string_literal: true

require 'test_helper'
require 'fileutils'
require 'tmpdir'

describe RuboCop::Cop::Munra::ModelSpecStructure do
  subject { RuboCop::Cop::Munra::ModelSpecStructure }

  let(:filename) { 'spec/models/foo_spec.rb' }
  let(:offenses) { inspect_cop(subject, source, filename) }
  let(:messages) { offenses.map(&:message) }

  context 'when scopes uses describe' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          describe 'scopes' do
          end
        end
      RUBY
    end

    it 'registers a scopes wrapper offense' do
      assert_equal(1, offenses.size)
      assert_equal(
        "Use `context 'scopes'`, not `describe 'scopes'` or `describe 'scope'`.",
        offenses.first.message
      )
    end
  end

  context 'when associations uses describe' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          describe 'associations' do
          end
        end
      RUBY
    end

    it 'registers a section wrapper offense' do
      assert_equal(1, offenses.size)
      assert_equal(
        "Use `context 'associations'`, not `describe 'associations'`.",
        offenses.first.message
      )
    end
  end

  context 'when validations uses describe' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          describe 'validations' do
          end
        end
      RUBY
    end

    it 'registers a section wrapper offense' do
      assert_equal(1, offenses.size)
      assert_equal(
        "Use `context 'validations'`, not `describe 'validations'`.",
        offenses.first.message
      )
    end
  end

  context 'when ordered sections appear out of order' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          context 'validations' do
          end

          context 'associations' do
          end
        end
      RUBY
    end

    it 'registers an ordering offense' do
      assert_equal(
        [
          'Model specs must list `associations`, `validations`, then `context \'scopes\'` before other sections.'
        ],
        messages
      )
    end
  end

  context 'when ordered sections use the expected wrappers' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          context 'associations' do
            context 'when belong_to' do
            end

            context 'when have_many' do
            end

            context 'when have_one' do
            end

            context 'when have_one_attached' do
            end

            context 'when have_and_belong_to_many' do
            end
          end

          context 'validations' do
          end

          context 'scopes' do
            describe '.active' do
            end
          end

          describe 'other' do
          end
        end
      RUBY
    end

    it 'accepts the structure' do
      assert_empty(offenses)
    end
  end

  context 'when describe scope is used instead of scopes' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          describe 'scope' do
          end
        end
      RUBY
    end

    it 'registers a scopes wrapper offense' do
      assert_equal(
        ["Use `context 'scopes'`, not `describe 'scopes'` or `describe 'scope'`."],
        messages
      )
    end
  end

  context 'when multiple scopes contexts exist' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          context 'scopes' do
          end

          context 'scopes' do
          end

          context 'other' do
          end

          describe 'also' do
          end
        end
      RUBY
    end

    it 'registers an offense on each scopes context' do
      assert_equal(2, offenses.size)
      assert_equal(["Only one `context 'scopes'` is allowed."] * 2, messages)
    end
  end

  context 'when an association context has an unexpected name' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          context 'associations' do
            context 'when related' do
            end

            it 'skips examples' do
            end
          end
        end
      RUBY
    end

    it 'registers an association context offense' do
      assert_equal(
        [
          'Association contexts must match `when belong_to`, `when have_many`, ' \
          '`when have_one`, `when have_one_attached`, or `when have_and_belong_to_many`.'
        ],
        messages
      )
    end
  end

  context 'when a nested example group is not the root' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          context 'associations' do
            describe 'nested' do
              describe 'scopes' do
              end
            end
          end
        end
      RUBY
    end

    it 'ignores nested describe scopes wrappers' do
      assert_empty(offenses)
    end
  end

  context 'when the file is not a model spec path' do
    let(:filename) { 'spec/services/foo_spec.rb' }
    let(:source) do
      <<~RUBY
        RSpec.describe Foo do
          context 'associations' do
          end

          context 'validations' do
          end

          context 'scopes' do
            describe '.active' do
            end

            describe :symbol do
            end

            describe 1 do
            end
          end
        end
      RUBY
    end

    it 'does not look up model scopes' do
      assert_empty(offenses)
    end
  end

  context 'when a declared model scope is described at the root' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          describe '.active' do
          end

          describe '.other' do
          end

          context 'scopes' do
            describe '.active' do
            end

            describe '.unknown' do
            end

            describe 'not_a_scope' do
            end

            it 'skips examples' do
            end
          end
        end
      RUBY
    end

    it 'registers root and unknown scope offenses' do
      Dir.mktmpdir do |dir|
        FileUtils.mkdir_p(File.join(dir, 'app/models'))
        File.write(File.join(dir, 'app/models/foo.rb'), <<~RUBY)
          class Foo < ApplicationRecord
            scope :active, -> { where(active: true) }
          end
        RUBY

        Dir.chdir(dir) do
          path = File.join(dir, 'spec/models/foo_spec.rb')
          found = inspect_cop(subject, source, path)

          assert_equal(
            [
              'Move `describe \'.active\'` into `context \'scopes\'`.',
              '`describe \'.unknown\'` inside `context \'scopes\'` must match a model `scope :unknown`.'
            ],
            found.map(&:message)
          )
        end
      end
    end
  end

  context 'when declared scopes exist but scopes context is empty' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          context 'scopes' do
          end
        end
      RUBY
    end

    it 'skips nested scope checks' do
      Dir.mktmpdir do |dir|
        FileUtils.mkdir_p(File.join(dir, 'app/models'))
        File.write(File.join(dir, 'app/models/foo.rb'), <<~RUBY)
          class Foo < ApplicationRecord
            scope :active, -> { where(active: true) }
          end
        RUBY

        Dir.chdir(dir) do
          path = File.join(dir, 'spec/models/foo_spec.rb')
          found = inspect_cop(subject, source, path)

          assert_empty(found)
        end
      end
    end
  end

  context 'when declared scopes exist without a scopes context' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          describe '.active' do
          end
        end
      RUBY
    end

    it 'registers only the root scope offense' do
      Dir.mktmpdir do |dir|
        FileUtils.mkdir_p(File.join(dir, 'app/models'))
        File.write(File.join(dir, 'app/models/foo.rb'), <<~RUBY)
          class Foo < ApplicationRecord
            scope :active, -> { where(active: true) }
          end
        RUBY

        Dir.chdir(dir) do
          path = File.join(dir, 'spec/models/foo_spec.rb')
          found = inspect_cop(subject, source, path)

          assert_equal(
            ['Move `describe \'.active\'` into `context \'scopes\'`.'],
            found.map(&:message)
          )
        end
      end
    end
  end

  context 'when an association context has no description' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          context 'associations' do
            context do
            end

            it 'keeps a begin body' do
            end
          end
        end
      RUBY
    end

    it 'registers an association context offense' do
      assert_equal(
        [
          'Association contexts must match `when belong_to`, `when have_many`, `when have_one`, `when have_one_attached`, or `when have_and_belong_to_many`.'
        ],
        messages
      )
    end
  end

  context 'when the model file is missing for a model spec' do
    let(:filename) { '/tmp/missing-app/spec/models/missing_spec.rb' }
    let(:source) do
      <<~RUBY
        RSpec.describe Missing, type: :model do
          context 'scopes' do
            describe '.active' do
            end
          end
        end
      RUBY
    end

    it 'skips scope name checks' do
      assert_empty(offenses)
    end
  end

  context 'when a namespaced model spec maps to a nested model path' do
    let(:source) do
      <<~RUBY
        RSpec.describe Admin::User, type: :model do
          describe '.active' do
          end

          context 'scopes' do
            describe '.active' do
            end

            describe '.unknown' do
            end
          end
        end
      RUBY
    end

    it 'reads scopes from app/models under the same namespace' do
      Dir.mktmpdir do |dir|
        FileUtils.mkdir_p(File.join(dir, 'app/models/admin'))
        File.write(File.join(dir, 'app/models/admin/user.rb'), <<~RUBY)
          class Admin::User < ApplicationRecord
            scope :active, -> { where(active: true) }
          end
        RUBY

        path = File.join(dir, 'spec/models/admin/user_spec.rb')
        found = inspect_cop(subject, source, path)

        assert_equal(
          [
            'Move `describe \'.active\'` into `context \'scopes\'`.',
            '`describe \'.unknown\'` inside `context \'scopes\'` must match a model `scope :unknown`.'
          ],
          found.map(&:message)
        )
      end
    end
  end

  context 'when the model file cannot be read' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          context 'scopes' do
            describe '.active' do
            end
          end
        end
      RUBY
    end

    it 'skips scope name checks without raising' do
      Dir.mktmpdir do |dir|
        models = File.join(dir, 'app/models')
        FileUtils.mkdir_p(models)
        model_path = File.join(models, 'foo.rb')
        File.write(model_path, "class Foo\n  scope :active, -> { all }\nend\n")
        File.chmod(0o000, model_path)

        begin
          path = File.join(dir, 'spec/models/foo_spec.rb')
          found = inspect_cop(subject, source, path)

          assert_empty(found)
        ensure
          File.chmod(0o644, model_path)
        end
      end
    end
  end

  context 'when OrderedSections is overridden' do
    let(:offenses) do
      inspect_cop(
        subject,
        source,
        filename,
        'OrderedSections' => %w[validations associations scopes]
      )
    end

    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          context 'associations' do
          end

          context 'validations' do
          end
        end
      RUBY
    end

    it 'uses the configured section order' do
      assert_equal(
        [
          'Model specs must list `associations`, `validations`, then `context \'scopes\'` before other sections.'
        ],
        messages
      )
    end
  end

  context 'when associations has no body' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          context 'associations' do
          end
        end
      RUBY
    end

    it 'accepts an empty associations section' do
      assert_empty(offenses)
    end
  end

  context 'when covering defensive node guards' do
    let(:cop) { subject.new(RuboCop::Config.new({}, '/'), nil) }
    let(:non_block) { parse_source('foo') }
    let(:it_block) { parse_source("it 'works' do\nend") }
    let(:describe_without_args) { parse_source("describe do\nend") }
    let(:context_without_args) { parse_source("context do\nend") }
    let(:describe_symbol) { parse_source("describe :active do\nend") }

    it 'rejects non-section nodes and nil-safe argument reads' do
      assert_equal(false, cop.send(:section_node?, non_block))
      assert_equal(false, cop.send(:section_node?, block_without_send))
      assert_nil(cop.send(:section_label, block_without_send))
      assert_nil(cop.send(:section_label, it_block))
      assert_nil(cop.send(:section_label, describe_without_args))
      assert_nil(cop.send(:section_label, context_without_args))
      assert_nil(cop.send(:scope_method_name, describe_without_args))
      assert_nil(cop.send(:scope_method_name, describe_symbol))
    end
  end

  context 'when the path contains spec/models but is not a _spec file' do
    let(:cop) { subject.new(RuboCop::Config.new({}, '/'), nil) }
    let(:processed_source) do
      RuboCop::ProcessedSource.new("RSpec.describe Foo do\nend", RUBY_VERSION.to_f, '/tmp/app/spec/models/README.md')
    end

    it 'does not resolve a model path' do
      cop.begin_investigation(processed_source)

      assert_nil(cop.send(:model_path_for_spec))
    end
  end

  context 'when ordered section wrappers see argument-free describes' do
    let(:processed_source) do
      RuboCop::ProcessedSource.new("describe('model') { }", RUBY_VERSION.to_f)
    end
    let(:cop) { subject.new(RuboCop::Config.new({}, '/'), nil) }
    let(:sections) { [parse_source("describe do\nend"), parse_source("context do\nend")] }

    it 'skips labels without names' do
      cop.begin_investigation(processed_source)
      cop.send(:check_ordered_section_wrappers, sections)
      cop.send(:check_scopes_wrappers, sections)
      cop.send(:check_scope_examples, sections)

      assert_empty(cop.send(:complete_investigation).offenses)
    end
  end

  context 'when scopes wrapper counting sees argument-free contexts' do
    let(:processed_source) do
      RuboCop::ProcessedSource.new(<<~RUBY, RUBY_VERSION.to_f)
        context 'scopes' do
        end
      RUBY
    end
    let(:cop) { subject.new(RuboCop::Config.new({}, '/'), nil) }
    let(:sections) do
      [
        parse_source("context 'scopes' do\nend"),
        parse_source("context 'scopes' do\nend"),
        parse_source("context do\nend")
      ]
    end

    it 'still flags duplicate scopes contexts' do
      cop.begin_investigation(processed_source)
      cop.send(:check_scopes_wrappers, sections)

      assert_equal(
        ["Only one `context 'scopes'` is allowed."] * 2,
        cop.send(:complete_investigation).offenses.map(&:message)
      )
    end
  end

  context 'when a non-scope describe sits at the root beside a model scope' do
    let(:source) do
      <<~RUBY
        RSpec.describe Foo, type: :model do
          describe 'helpers' do
          end

          describe do
          end
        end
      RUBY
    end

    it 'skips describes that are not dotted scope names' do
      Dir.mktmpdir do |dir|
        FileUtils.mkdir_p(File.join(dir, 'app/models'))
        File.write(File.join(dir, 'app/models/foo.rb'), <<~RUBY)
          class Foo < ApplicationRecord
            scope :active, -> { where(active: true) }
          end
        RUBY

        Dir.chdir(dir) do
          path = File.join(dir, 'spec/models/foo_spec.rb')
          found = inspect_cop(subject, source, path)

          assert_empty(found)
        end
      end
    end
  end
end
