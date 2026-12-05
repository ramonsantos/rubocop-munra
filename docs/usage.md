# Using rubocop-munra

`rubocop-munra` is a RuboCop plugin. It adds the `Munra` department: cops for Rails application conventions used by Munra apps. It runs on Ruby 3.2.0 and newer. Defaults live in this gem. Each app turns cops on or off and overrides options in its own `.rubocop.yml`. Do not copy cop source into the app.

Published HTML docs (Antora): https://ramonsantos.github.io/rubocop-munra/

## Install

From RubyGems:

```ruby
# Gemfile
gem 'rubocop-munra'
```

From a path checkout:

```ruby
# Gemfile
gem 'rubocop-munra', path: '../../rubocop-munra'
```

From Git:

```ruby
gem 'rubocop-munra', git: 'https://github.com/ramonsantos/rubocop-munra.git', branch: 'main'
```

Then:

```bash
bundle install
```

## Enable the plugin

In the app's `.rubocop.yml`:

```yaml
plugins:
  - rubocop-munra
```

RuboCop loads `RuboCop::Munra::Plugin`, which points at this gem's [`config/default.yml`](../config/default.yml). That file enables the `Munra` department and each cop's default options.

Check that the plugin is visible:

```bash
bundle exec rubocop --show-cops Munra
```

## Department and cop switches

Disable the whole department:

```yaml
Munra:
  Enabled: false
```

Disable one cop and keep the rest:

```yaml
Munra/NoLeadingDot:
  Enabled: false
```

Run a single cop while you adopt it:

```bash
bundle exec rubocop --only Munra/NoLeadingDot
```

Ignore it in one file:

```ruby
# rubocop:disable Munra/NoLeadingDot
chain
  .call
# rubocop:enable Munra/NoLeadingDot
```

## Limit where a cop runs

`Include` and `Exclude` are relative to the app, not to this gem.

```yaml
Munra/NoLeadingDot:
  Include:
    - app/**/*.rb
  Exclude:
    - db/schema.rb
    - vendor/**/*
```

`Include` replaces the cop's default include list when you set it. `Exclude` is merged with the default excludes. Prefer `Exclude` when you only want to skip a few paths.

## Override cop options

Domain values (attribute names, superclasses, allowed files) are keys in `config/default.yml`, not constants inside the cop. Override the keys you need. Omitted keys keep the gem default.

```yaml
Munra/SomeCop:
  Enabled: true
  SomeOption: value
```

The generated cop page lists every key, its type, and the default. Read that page before inventing a key. Unknown keys are reported by RuboCop as configuration errors.

## What each cop accepts

Cop behavior is documented on the cop class (`@example` in the source) and generated into AsciiDoc:

[`docs/modules/ROOT/pages/cops_munra.adoc`](modules/ROOT/pages/cops_munra.adoc)

HTML version: https://ramonsantos.github.io/rubocop-munra/rubocop-munra/cops_munra.html

Regenerate after changing a cop comment or `config/default.yml`:

```bash
bundle exec rake generate_cops_documentation
```

The page is produced by RuboCop's `CopsDocumentationGenerator`. Do not edit it by hand. Change the cop's comment or the YAML default, then run the task again.

`DocumentationBaseURL` in `config/default.yml` is the prefix RuboCop uses for "see documentation" links. It points at the published GitHub Pages site. `DocumentationExtension` is `.html`.

## Develop this gem

```bash
bundle install
bundle exec rubocop
bundle exec rake test
```

`rake test` fails if line or branch coverage of `lib/` drops below 100%. `rake` runs the tests and RuboCop.

See [AGENTS.md](../AGENTS.md) for how new cops, tests, and docs are added.
