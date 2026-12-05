# rubocop-munra

Custom RuboCop cops (department `Munra`) for Rails application conventions.

## Installation (local path)

```ruby
# Gemfile (ex.: app em weppy/escolar → gem em ../../rubocop-munra)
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

Configure cops under `Munra/*` (paths, excludes, and options such as `Munra/AdminPolicy` → `AllowedResolveFiles` stay in the consuming app).

## Development

```bash
bundle install
bundle exec rake test
bundle exec rake install   # optional: install gem locally
```