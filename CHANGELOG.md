## [Unreleased]

## [1.2.0] - 2026-12-08

### Added

- `Munra/SingleLineBoolean`

## [1.1.0] - 2026-12-07

### Changed

- `Munra/AdminPolicy` ignores `resolve` and no longer reads `AllowedResolveFiles`.
- `Munra/NoLeadingDot` flags a chained call split by a dot at either end of the line and autocorrects by joining the dot and the method name onto the same line.

## [1.0.0] - 2026-12-05

### Added

- `Munra/AddressFieldsOrder`
- `Munra/BrazilianStateInclusion`
- `Munra/DigitsOnlyAttributes`
- `Munra/LiteralExpectation`
- `Munra/ModelSpecStructure`
- `Munra/NoCurrentDateInSystemSpec`
- `Munra/NoMixedExampleSiblings`
- `Munra/OneExamplePerContext`
- `Munra/PolicyBlankDeny`
- `Munra/ValidationsBeforeCallbacks`

### Changed

- `Munra/AdminPolicy` recognizes `module Admin; class FooPolicy` and matches
  `AllowedResolveFiles` against the relative path (not the basename alone).

### Fixed

- `Munra/NoTransactionExit` recognizes local, ivar, `self`, and safe-navigation
  receivers, plus `itblock` transaction bodies
- `Munra/AdminPolicy` matches `AllowedResolveFiles` against the project-relative
  path when RuboCop inspects an absolute file path
- `Munra/ServiceObject` tracks `public` / `protected` after `private`, and skips
  the configured service base class
- `Munra/DigitsOnlyAttributes` considers every symbol argument on `validates` and
  `before_validation`
- `Munra/ValidationsBeforeCallbacks` treats `around_*`, commit, rollback, and
  touch callbacks as ordering barriers
- `Munra/NoLeadingDot` autocorrect preserves `&.`
- `Munra/LiteralExpectation` and `Munra/NoSharedExamples` honor extra methods from
  config (no fixed `RESTRICT_ON_SEND` filter)
- `Munra/AddressStateSelect` no longer matches `collection_select` /
  `rich_text_field` as substring helpers
- `Munra/PolicyBlankDeny` flags `record.account_id&.blank?`
- `Munra/LetLayout` treats `{` / `do |args|` as block openers and `}` as a closer
- Quote YAML `on` in `Munra/BuiltinValidationOptions` so it is not loaded as `true`
- RSpec helpers recognize focused, pending, and `feature` aliases

## [0.2.0] - 2026-12-05

### Added

- `Munra/AddressStateSelect`
- `Munra/AdminPolicy`
- `Munra/BuiltinValidationOptions`
- `Munra/CustomValidator`
- `Munra/EmailFormat`
- `Munra/FlashSuccessLocaleName`
- `Munra/FlashSuccessName`
- `Munra/FullErrorMessages`
- `Munra/LetLayout`
- `Munra/NamedSubjectLayout`
- `Munra/NoHumanAttributeName`
- `Munra/NoInlineValidation`
- `Munra/NoLeadingDot`
- `Munra/NoSharedExamples`
- `Munra/NoSpecMethod`
- `Munra/NoTransactionExit`
- `Munra/ServiceObject`
- `Munra/SuccessErrorSiblings`
- Antora documentation site on GitHub Pages

## [0.1.0] - 2026-11-29

- Initial plugin scaffold (LintRoller entrypoint and Munra helpers; no cops yet)
