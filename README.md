# rubocop-munra

[![Gem Version](https://badge.fury.io/rb/rubocop-munra.svg)](https://rubygems.org/gems/rubocop-munra)
[![CI](https://github.com/ramonsantos/rubocop-munra/actions/workflows/ci.yml/badge.svg)](https://github.com/ramonsantos/rubocop-munra/actions/workflows/ci.yml)
[![Docs](https://img.shields.io/badge/docs-GitHub%20Pages-blue)](https://ramonsantos.github.io/rubocop-munra/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE.txt)

Custom [RuboCop](https://github.com/rubocop/rubocop) Munra cops for Rails application conventions.
The gem ships **28 cops** covering models and validations, Pundit-style policies, service objects, RSpec layout, ERB/forms, flash/i18n, and a few general style rules.

Defaults live in this gem. Each app enables the plugin and overrides only what it needs in `.rubocop.yml`.

| | |
| --- | --- |
| **Gem** | [rubocop-munra on RubyGems](https://rubygems.org/gems/rubocop-munra) |
| **Docs** | [Published Antora site](https://ramonsantos.github.io/rubocop-munra/) |
| **Cop reference** | [Munra cops](https://ramonsantos.github.io/rubocop-munra/rubocop-munra/cops_munra.html) |
| **Changelog** | [CHANGELOG.md](CHANGELOG.md) |
| **Source** | [github.com/ramonsantos/rubocop-munra](https://github.com/ramonsantos/rubocop-munra) |

## Requirements

- **Ruby** >= 3.2.0 (CI also runs on 3.3, 3.4, and 4.0)
- **RuboCop** >= 1.72, < 2.0 (plugin system via [lint_roller](https://github.com/standardrb/lint_roller))

## Installation

Add the gem to the application `Gemfile` (typically in the `:development` / `:test` groups, with `require: false`):

```ruby
gem 'rubocop-munra', require: false
```

Then:

```bash
bundle install
```

### Other install sources

Local checkout (while developing the gem):

```ruby
gem 'rubocop-munra', path: '../rubocop-munra', require: false
```

From Git:

```ruby
gem 'rubocop-munra',
    git: 'https://github.com/ramonsantos/rubocop-munra.git',
    branch: 'main',
    require: false
```

Full install notes: [Installation](https://ramonsantos.github.io/rubocop-munra/rubocop-munra/installation.html).

## Usage

Tell RuboCop to load the plugin in `.rubocop.yml`:

```yaml
plugins:
  - rubocop-munra
```

RuboCop loads `RuboCop::Munra::Plugin`, which registers the `Munra` department and the defaults from [`config/default.yml`](config/default.yml).

Confirm the cops are visible:

```bash
bundle exec rubocop --show-cops Munra
```

Run a single cop while adopting it:

```bash
bundle exec rubocop --only Munra/NoLeadingDot
```

### Disable or limit cops

Turn off the whole department:

```yaml
Munra:
  Enabled: false
```

Disable one cop:

```yaml
Munra/NoLeadingDot:
  Enabled: false
```

Limit paths (`Include` replaces the cop default; `Exclude` merges):

```yaml
Munra/NoLeadingDot:
  Include:
    - app/**/*.rb
  Exclude:
    - db/schema.rb
    - vendor/**/*
```

Inline disable (prefer config when possible):

```ruby
# rubocop:disable Munra/NoLeadingDot
chain
  .call
# rubocop:enable Munra/NoLeadingDot
```

### Override domain options

Attribute names, superclasses, helpers, and similar domain values are **config keys**, not hard-coded constants in the cops. Override only what differs from the gem defaults:

```yaml
Munra/ServiceObject:
  ExpectedSuffix: Service
  ExpectedSuperclass: ApplicationService
  RequirePrivateCall: true

Munra/AdminPolicy:
  ExpectedSuperclass: Admin::ApplicationPolicy
  ForbiddenMethods:
    - new?
    - edit?
  AllowedResolveFiles:
    - app/policies/admin/special_policy.rb

Munra/DigitsOnlyAttributes:
  Attributes:
    - cpf
    - phone
    - address_zip_code
  NormalizerMethod: normalizes_digits_only

Munra/ModelSpecStructure:
  OrderedSections:
    - associations
    - validations
    - scopes

Munra/PolicyBlankDeny:
  BlankAttributes:
    - account_id
    - employee_id
```

Every key, type, and default is listed on the [Munra cops](https://ramonsantos.github.io/rubocop-munra/rubocop-munra/cops_munra.html) page.
Unknown keys are reported by RuboCop as configuration errors.

More patterns (`Include` / `Exclude`, department switches, adoption tips): [Usage](https://ramonsantos.github.io/rubocop-munra/rubocop-munra/usage.html).

## Cops

All cops are **enabled by default**. Grouped by concern; full examples and options live in the [cop reference](https://ramonsantos.github.io/rubocop-munra/rubocop-munra/cops_munra.html).

### Models and validations

| Cop | Purpose |
| --- | --- |
| `Munra/BrazilianStateInclusion` | State attributes validate inclusion in the configured constant |
| `Munra/BuiltinValidationOptions` | Prefer `validates_with` over custom shorthand keys |
| `Munra/CustomValidator` | Custom validators inherit `ActiveModel::Validator` |
| `Munra/DigitsOnlyAttributes` | Digit attributes use the configured normalizer |
| `Munra/EmailFormat` | Email attributes use the configured validator |
| `Munra/NoInlineValidation` | Prefer `validates_with` over inline `validate` |
| `Munra/ValidationsBeforeCallbacks` | Validations before ActiveRecord callbacks |

### Views, forms, and i18n

| Cop | Purpose |
| --- | --- |
| `Munra/AddressFieldsOrder` | Address fields in views follow the configured order |
| `Munra/AddressStateSelect` | Prefer configured state select helpers in ERB |
| `Munra/FlashSuccessLocaleName` | Success locale strings interpolate the name |
| `Munra/FlashSuccessName` | Flash success `t` calls pass the name key |
| `Munra/NoHumanAttributeName` | Prefer `I18n.t` over `human_attribute_name` |

### Policies and services

| Cop | Purpose |
| --- | --- |
| `Munra/AdminPolicy` | Admin policies inherit the configured base |
| `Munra/PolicyBlankDeny` | Blank id guards must deny access |
| `Munra/ServiceObject` | `*Service` objects follow the configured shape |
| `Munra/NoTransactionExit` | No `return` / `next` in transaction blocks |

### RSpec

| Cop | Purpose |
| --- | --- |
| `Munra/FullErrorMessages` | Assert full error sets with `eq`, not `include` |
| `Munra/LetLayout` | Blank lines and order for `let` / `let!` |
| `Munra/LiteralExpectation` | Expectations use literals, not formatters or `t` |
| `Munra/ModelSpecStructure` | Model specs order associations, validations, scopes |
| `Munra/NamedSubjectLayout` | Named `subject` first; do not repeat its body |
| `Munra/NoCurrentDateInSystemSpec` | System specs use fixed dates |
| `Munra/NoMixedExampleSiblings` | Do not mix bare `it` with sibling `context` |
| `Munra/NoSharedExamples` | Disallow shared examples / contexts |
| `Munra/NoSpecMethod` | No `def` in spec files |
| `Munra/OneExamplePerContext` | One `it` / `specify` per `describe` / `context` |
| `Munra/SuccessErrorSiblings` | Restricted `when success` / `when error` siblings |

### Style

| Cop | Purpose |
| --- | --- |
| `Munra/NoLeadingDot` | No leading-dot method chains |

## Documentation

Consumer documentation is built with [Antora](https://antora.org/) and published to GitHub Pages:

- [Home](https://ramonsantos.github.io/rubocop-munra/)
- [Installation](https://ramonsantos.github.io/rubocop-munra/rubocop-munra/installation.html)
- [Usage](https://ramonsantos.github.io/rubocop-munra/rubocop-munra/usage.html)
- [Munra cops](https://ramonsantos.github.io/rubocop-munra/rubocop-munra/cops_munra.html) — per-cop `@example` blocks and config keys

Source pages live under [`docs/modules/ROOT/pages/`](docs/modules/ROOT/pages/). The cop reference (`cops_munra.adoc`) is **generated** — do not edit it by hand:

```bash
bundle exec rake generate_cops_documentation
npm ci && npm run build:docs
```

RuboCop “See documentation” links use `DocumentationBaseURL` in `config/default.yml`, which points at the published site.

Contributor-oriented notes also live in [`docs/usage.md`](docs/usage.md) (pointer to the site and how docs are maintained).

## Development

Development targets **Ruby 3.2.0** (`.ruby-version`). The published gem stays compatible with every Ruby from that version upward.

```bash
bundle install
bundle exec rubocop
bundle exec rake test
bundle exec rake generate_cops_documentation
npm ci && npm run build:docs
```

`bundle exec rake` runs the test task and RuboCop.

`rake test` starts SimpleCov. Line and branch coverage of `lib/**/*.rb` must stay at **100%**. See [AGENTS.md](AGENTS.md) for how cops, tests, config, and docs are added.

### Project layout

| Piece | Where |
| --- | --- |
| Cop | `lib/rubocop/cop/munra/<snake_case>.rb` |
| Defaults / options | `config/default.yml` (`Munra/<CopName>`) |
| Cop test | `test/rubocop/cop/munra/<snake_case>_test.rb` |
| User guides | `docs/modules/ROOT/pages/` |
| Generated cop reference | `docs/modules/ROOT/pages/cops_munra.adoc` |

## Contributing

Issues and pull requests are welcome in English. A cop PR should link the issue (`Closes #N`) and describe the cop, its config keys, and how apps override them.

This project follows the [Ruby Community Conduct Guideline](CODE_OF_CONDUCT.md).

## License

Released under the [MIT License](LICENSE.txt).
