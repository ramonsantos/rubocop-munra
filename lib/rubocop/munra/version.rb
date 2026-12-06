# frozen_string_literal: true

module RuboCop
  # Namespace for the rubocop-munra plugin.
  #
  # Nested so the gemspec can load this file before RuboCop is on the load path.
  # Compact style (`module RuboCop::Munra`) needs that constant to exist already.
  module Munra
    # Gem version. Keep in sync with the changelog.
    VERSION = '0.2.0'
    # String form required by LintRoller::About.
    STRING = VERSION
  end
end
