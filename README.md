# rubocop-munra

Custom RuboCop cops (department `Munra`) for Rails application conventions.

Requires Ruby 3.2.0 or newer.

**Documentation:** https://ramonsantos.github.io/rubocop-munra/

**Changelog:** [CHANGELOG.md](CHANGELOG.md)

## Installation

```ruby
# Gemfile
gem 'rubocop-munra'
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

Disable a cop or override options:

```yaml
Munra/NoLeadingDot:
  Enabled: false

Munra/ServiceObject:
  ExpectedSuperclass: ApplicationService
  RequirePrivateCall: true
```

More configuration examples (`Include` / `Exclude`, department switches): [Usage](https://ramonsantos.github.io/rubocop-munra/rubocop-munra/usage.html).

Per-cop reference (28 cops): [Munra cops](https://ramonsantos.github.io/rubocop-munra/rubocop-munra/cops_munra.html).

## Cops

| Cop | Purpose |
| --- | --- |
| `Munra/AddressFieldsOrder` | Address fields in views follow the configured order |
| `Munra/AddressStateSelect` | Prefer configured state select helpers in ERB |
| `Munra/AdminPolicy` | Admin policies inherit the configured base |
| `Munra/BrazilianStateInclusion` | State attributes validate inclusion in the configured constant |
| `Munra/BuiltinValidationOptions` | Prefer `validates_with` over custom shorthand keys |
| `Munra/CustomValidator` | Custom validators inherit `ActiveModel::Validator` |
| `Munra/DigitsOnlyAttributes` | Digit attributes use the configured normalizer |
| `Munra/EmailFormat` | Email attributes use the configured validator |
| `Munra/FlashSuccessLocaleName` | Success locale strings interpolate the name |
| `Munra/FlashSuccessName` | Flash success `t` calls pass the name key |
| `Munra/FullErrorMessages` | Assert full error sets with `eq`, not `include` |
| `Munra/LetLayout` | Blank lines and order for `let` / `let!` |
| `Munra/LiteralExpectation` | Expectations use literals, not formatters or `t` |
| `Munra/ModelSpecStructure` | Model specs order associations, validations, scopes |
| `Munra/NamedSubjectLayout` | Named `subject` first; do not repeat its body |
| `Munra/NoCurrentDateInSystemSpec` | System specs use fixed dates |
| `Munra/NoHumanAttributeName` | Prefer `I18n.t` over `human_attribute_name` |
| `Munra/NoInlineValidation` | Prefer `validates_with` over inline `validate` |
| `Munra/NoLeadingDot` | No leading-dot method chains |
| `Munra/NoMixedExampleSiblings` | Do not mix bare `it` with sibling `context` |
| `Munra/NoSharedExamples` | Disallow shared examples / contexts |
| `Munra/NoSpecMethod` | No `def` in spec files |
| `Munra/NoTransactionExit` | No `return` / `next` in transaction blocks |
| `Munra/OneExamplePerContext` | One `it` / `specify` per `describe` / `context` |
| `Munra/PolicyBlankDeny` | Blank id guards must deny access |
| `Munra/ServiceObject` | `*Service` objects follow the configured shape |
| `Munra/SuccessErrorSiblings` | Restricted `when success` / `when error` siblings |
| `Munra/ValidationsBeforeCallbacks` | Validations before ActiveRecord callbacks |

## Development

Development uses Ruby 3.2.0 (`.ruby-version`). The gem stays compatible with every Ruby from that version upward.

```bash
bundle install
bundle exec rubocop
bundle exec rake test
bundle exec rake generate_cops_documentation
npm ci && npm run build:docs
```

`rake test` requires 100% line and branch coverage of `lib/`. See [AGENTS.md](AGENTS.md).
