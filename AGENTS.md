# AGENTS.md — rubocop-munra

RuboCop plugin (department `Munra`) consumed by Rails apps through Bundler (`path:`, `git:`, or RubyGems).

Write code, comments, docs, commit messages, issues, and pull requests in English.

## Git

Treat the session as **Orca** when the working tree path contains `/orca/workspaces/` or when `ORCA=1` is set in the environment. Otherwise treat it as a local (non-Orca) session.

### Inside Orca

Stage, commit, push, and open pull requests as the issue or task requires. Use English commit messages and PR bodies. A cop PR links the issue (`Closes #N`) and describes the cop, the config keys, and how to override them. Do not leave finished work unstaged or unpushed when the card asks for a PR.

### Outside Orca

Do not stage or commit. Never run `git add`, `git restore --staged`, `git rm`, or `git commit`. Leave every change unstaged in the working tree. The user reviews the diff locally and stages and commits it.

Do not push unless the user asks.

## Ruby

Develop on Ruby 3.2.0, the oldest version this gem supports. `.ruby-version` pins rbenv to that interpreter. Before running Bundler, RuboCop, or tests, `ruby -v` must report 3.2.0.

The published gem must run on every Ruby from 3.2.0 upward. Do not use syntax or standard-library behavior added after 3.2.0. Keep `required_ruby_version` at `>= 3.2.0` in the gemspec and `TargetRubyVersion: 3.2` in `.rubocop.yml`.

## Layout

| Piece | Where |
| --- | --- |
| Cop | `lib/rubocop/cop/munra/<snake_case>.rb` |
| Defaults / options | `config/default.yml` (`Munra/<CopName>`) |
| Cop test | `test/rubocop/cop/munra/<snake_case>_test.rb` (Minitest) |
| Other class test | `test/` path that mirrors `lib/`, one test class per implementation class |
| User guide | `docs/modules/ROOT/pages/` (`installation.adoc`, `usage.adoc`) |
| Generated cop reference | `docs/modules/ROOT/pages/cops_munra.adoc` |

`lib/rubocop/cop/munra.rb` `require`s every file in `munra/` in alphabetical order. Helpers use the `00_` prefix so they load before cops. Do not edit the loader when adding a cop.

Keep `Munra/<CopName>` entries in `config/default.yml` in alphabetical order by cop name. Whenever a cop is added or removed, leave the remaining declarations sorted among themselves.

The generated `docs/modules/ROOT/pages/cops_munra.adoc` must list cops in alphabetical order by name as well. After adding or removing a cop, regenerate the reference and confirm the sections stay sorted.

## After every change

Run both, and do not finish while either fails:

```bash
bundle exec rubocop
bundle exec rake test
```

`rake test` starts SimpleCov. Line and branch coverage of `lib/**/*.rb` must stay at 100% for the run and for each file (`minimum_coverage` / `minimum_coverage_by_file` in `test/test_helper.rb`). Do not lower those thresholds to make a change pass. Cover the new paths instead.

`bundle exec rake` runs the test task and RuboCop.

## Tests

- Write examples with Minitest's spec DSL: `describe`, `context`, `let`, `subject`, and `it` (`test/test_helper.rb`). Do not add examples as `def test_*` methods. `context` groups a condition. `subject` is the object under test. `let` holds the other values an example needs.
- Do not leave a bare `it` as a sibling of a nested `describe` / `context`. Wrap that example in its own `context` (preferred) or `describe` so every `it` sits under a grouping block.
- Prefer `let` (and `subject`) over local variables inside `it` blocks. If a value is assigned and then used in assertions, move it to a `let` on the surrounding `describe` / `context`. Keep a local only when it cannot live in `let` (for example a path bound inside `Dir.mktmpdir`).
- One spec file per implementation class. A cop `Munra/NoLeadingDot` is specified in `test/rubocop/cop/munra/no_leading_dot_test.rb`. A mixin or plugin class gets its own file; do not fold several classes into one unrelated spec.
- Prefer unit tests that call the class directly. Build real AST with `parse_source` / `inspect_cop` (`test/test_helper.rb`) and real config objects. Also keep integration coverage for plugin loading and the default config file.
- Do not use mocks, stubs, or spies unless the dependency cannot be constructed in-process (network, clock, process). A small `Struct` for a LintRoller context is not a mock. Do not stub RuboCop, the file system, or the class under test.
- Assert the behavior of the implementation: offenses, config keys, and return values. Do not assert private call sequences.
- Within an `it`, keep comparable assertions in alphabetical order: constant paths by full namespace and class name, config dig keys and similar string identifiers by the key being asserted. Sort each homogeneous list among itself (for example department options together, then cop names together).
- Cop tests go through `inspect_cop`. Pass `cop_config` when the example depends on an override.

## Documentation

Document public classes, modules, and non-obvious methods with YARD comments in English (`@param`, `@return`, `@example` where a sample helps).

Cop classes need a prose description and `@example` blocks (`# bad` / `# good`) so RuboCop's documentation generator can render them. Domain constants (attribute names, superclasses, allowed files) belong in `config/default.yml` and are read with `cop_config`. Generic style or RSpec conventions may stay in code.

When a cop, its comment, or `config/default.yml` changes, regenerate the reference:

```bash
bundle exec rake generate_cops_documentation
```

Do not hand-edit `docs/modules/ROOT/pages/cops_munra.adoc` or `docs/modules/ROOT/pages/cops.adoc`. After `rake generate_cops_documentation`, the cop sections in `cops_munra.adoc` must remain in alphabetical order by cop name. Include the regenerated files in the same change set (commit them under Orca Git rules; leave them unstaged outside Orca).

Consumer guides are the Antora pages under `docs/modules/ROOT/pages/` (`installation.adoc`, `usage.adoc`, `index.adoc`). Update those when install or configuration behavior changes. Keep working examples of enabling the plugin, disabling a cop, `Include` / `Exclude`, and overriding real option keys (for example `Munra/ServiceObject`). `docs/usage.md` is only a pointer to the published site and contributor notes.

## New cop

1. Implement `lib/rubocop/cop/munra/<snake_case>.rb` with class docs and examples.
2. Register defaults under `Munra/<CopName>` in `config/default.yml`, inserted in alphabetical order among the other cops.
3. Add `test/rubocop/cop/munra/<snake_case>_test.rb` using the Minitest spec DSL rules above.
4. Update `test/rubocop/munra/load_test.rb`: assert the new constant and the `Munra/<CopName>` config dig, both in alphabetical order among the existing asserts.
5. Run RuboCop, the full test suite (100% coverage), and `rake generate_cops_documentation`. Confirm `cops_munra.adoc` sections stay alphabetical.
6. Follow the Git rules above (commit/push/PR in Orca; leave unstaged outside Orca).
7. In the consuming app, set only `Include`, `Exclude`, and overrides in `.rubocop.yml`. Do not copy the cop into the app.

## GitHub

Issues, pull requests, and review comments are in English. A cop pull request links the issue (`Closes #N`) and describes the cop, the config keys, and how to override them.

## Workspace

Tasks that touch cops and a consuming app should use a multi-root workspace (app + this gem).
