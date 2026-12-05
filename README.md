# rubocop-munra

Custom RuboCop cops (department `Munra`) for Rails application conventions.

## Installation

```ruby
# Gemfile
gem 'rubocop-munra', path: '../../rubocop-munra'
```

```bash
bundle install
```

## Usage

In `.rubocop.yml`:

```yaml
plugins:
  - rubocop-munra
```

Enable or disable the department, restrict paths, and override cop options in the app. The gem keeps the defaults.

Configuration examples, `Include` / `Exclude`, and option overrides: [docs/usage.md](docs/usage.md).

Per-cop reference (generated from the cop sources): [docs/modules/ROOT/pages/cops_munra.adoc](docs/modules/ROOT/pages/cops_munra.adoc).

## Development

```bash
bundle install
bundle exec rubocop
bundle exec rake test
bundle exec rake generate_cops_documentation
```

`rake test` requires 100% line and branch coverage of `lib/`. See [AGENTS.md](AGENTS.md).
