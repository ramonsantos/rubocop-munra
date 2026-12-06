# Using rubocop-munra

Consumer documentation is published with Antora:

https://ramonsantos.github.io/rubocop-munra/

Edit these pages (not this file) when install or configuration guidance changes:

- [`docs/modules/ROOT/pages/installation.adoc`](modules/ROOT/pages/installation.adoc)
- [`docs/modules/ROOT/pages/usage.adoc`](modules/ROOT/pages/usage.adoc)
- [`docs/modules/ROOT/pages/index.adoc`](modules/ROOT/pages/index.adoc)

Per-cop reference is generated — do not hand-edit it:

```bash
bundle exec rake generate_cops_documentation
```

## Develop this gem

```bash
bundle install
bundle exec rubocop
bundle exec rake test
```

`rake test` fails if line or branch coverage of `lib/` drops below 100%. `rake` runs the tests and RuboCop.

See [AGENTS.md](../AGENTS.md) for how new cops, tests, and docs are added.
