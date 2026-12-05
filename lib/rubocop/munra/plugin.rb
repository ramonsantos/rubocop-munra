# frozen_string_literal: true

require 'lint_roller'
require 'pathname'

module RuboCop
  module Munra
    # Registers rubocop-munra with RuboCop through the LintRoller plugin API.
    #
    # RuboCop calls {#about}, {#supported?}, and {#rules} when `.rubocop.yml`
    # lists `rubocop-munra` under `plugins`. The rules file is
    # `config/default.yml`, which holds the Munra department and each cop's
    # default options. Apps override those keys in their own `.rubocop.yml`.
    class Plugin < LintRoller::Plugin
      # @return [LintRoller::About] gem name, version, and a short description
      def about
        LintRoller::About.new(
          name: 'rubocop-munra',
          version: STRING,
          description: 'RuboCop cops for Rails application conventions.'
        )
      end

      # @param context [Object] object responding to `#engine` (for example `:rubocop`)
      # @return [Boolean] true when this plugin should load for the given engine
      def supported?(context)
        context.engine == :rubocop
      end

      # @param _context [Object] unused; present for the LintRoller API
      # @return [LintRoller::Rules] path to `config/default.yml`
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
