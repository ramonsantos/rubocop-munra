# frozen_string_literal: true

require_relative 'lib/rubocop/munra/version'

Gem::Specification.new do |spec|
  spec.name = 'rubocop-munra'
  spec.version = RuboCop::Munra::VERSION
  spec.authors = ['ramonsantos']
  spec.email = ['ramonsantos.pe@gmail.com']

  spec.summary = 'RuboCop plugin with Munra cops for Rails application conventions.'
  spec.description =
    'Custom RuboCop Munra cops for Rails conventions: models and validations, policies, ' \
    'service objects, RSpec layout, ERB/forms, and i18n. Enable the Munra cops ' \
    'via the RuboCop plugin API and override domain options in .rubocop.yml.'
  spec.homepage = 'https://ramonsantos.github.io/rubocop-munra/'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.2.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['documentation_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = 'https://github.com/ramonsantos/rubocop-munra'
  spec.metadata['bug_tracker_uri'] = 'https://github.com/ramonsantos/rubocop-munra/issues'
  spec.metadata['changelog_uri'] =
    'https://github.com/ramonsantos/rubocop-munra/blob/main/CHANGELOG.md'
  spec.metadata['allowed_push_host'] = 'https://rubygems.org'
  spec.metadata['default_lint_roller_plugin'] = 'RuboCop::Munra::Plugin'
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir.chdir(__dir__) do
    Dir[
      'lib/**/*',
      'config/default.yml',
      'LICENSE.txt',
      'README.md',
      'CHANGELOG.md'
    ].select { |path| File.file?(path) }
  end
  spec.bindir = 'exe'
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  spec.add_dependency('lint_roller', '~> 1.1')
  spec.add_dependency('rubocop', '>= 1.72', '< 2.0')
end
