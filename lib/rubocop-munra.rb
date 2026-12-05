# frozen_string_literal: true

# Entrypoint for the rubocop-munra gem.
#
# Loads RuboCop, the Munra department (helpers and cops), and the LintRoller
# plugin. Consumer apps should depend on this file via Bundler and list the
# gem under `plugins` in `.rubocop.yml`. See docs/usage.md.

require 'rubocop'

require_relative 'rubocop/munra/version'
require_relative 'rubocop/cop/munra'
require_relative 'rubocop/munra/plugin'
