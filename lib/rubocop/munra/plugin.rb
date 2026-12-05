# frozen_string_literal: true

require 'lint_roller'

module RuboCop
  module Munra
    # Integrates rubocop-munra with RuboCop's plugin system.
    class Plugin < LintRoller::Plugin
      def about
        LintRoller::About.new(
          name: 'rubocop-munra',
          version: Version::STRING,
          description: 'RuboCop cops for Rails application conventions.'
        )
      end

      def supported?(context)
        context.engine == :rubocop
      end

      def rules(_context)
        project_root = Pathname.new(__dir__).join('../../..')

        LintRoller::Rules.new(
          type: :path,
          config_format: :rubocop,
          value: project_root.join('config/default.yml')
        )
      end
    end
  end
end