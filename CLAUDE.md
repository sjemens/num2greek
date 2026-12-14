# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

`num2greek` is a Ruby gem with no runtime dependencies. It converts numbers to Modern Greek words. The public API:

```ruby
Num2Greek.convert(number, gender: :neuter, notation: nil)   # gender: :neuter | :masculine | :feminine
Num2Greek.convert_money(amount, notation: nil)               # euros and cents
Num2Greek.convert_decimal(whole, "fraction digits", negative: false, gender: :neuter)
Num2Greek.notation_from_locale(env = ENV)                    # => :c | :greek
Num2Greek.default_notation = :c | :greek | callable | nil    # where text's default notation comes from
```

It accepts Integers, plus Floats, Rationals and BigDecimals that have a finite decimal expansion, plus Strings. It supports |n| ≤ 10^15 − 1 (`Num2Greek::MAX`), with at most 15 significant digits after the decimal point. Negative numbers get the prefix `μείον`. A non-number, text that doesn't match the notation, a non-terminating fraction, NaN or Infinity, or an unknown gender raises `ArgumentError`. A number out of range raises `RangeError`.

## Commands

```sh
bundle install
bundle exec rake                                                    # tests and RuboCop (default task: test, test:rails, rubocop)
bundle exec rubocop -a                                              # lint and apply safe fixes
bundle exec rake test                                               # library, CLI and helper tests only
bundle exec rake test:rails                                         # Rails integration tests only
bundle exec ruby -Itest test/num2greek_test.rb -n test_gender       # run one test
bundle exec ruby -Itest test/num2greek_test.rb -n /thousand/        # run tests matching a pattern
exe/num2greek -g feminine 21                                        # run the command-line tool from the checkout
```

Tests use Minitest. `bigdecimal` and `railties` are in the Gemfile only for the tests (bigdecimal is no longer a default gem in Ruby 3.4). The gem has no runtime dependencies, and the library must not require either. A good way to check a change is to add `assert_greek "expected words", number` cases to `test/num2greek_test.rb`.

## How the conversion works (`lib/num2greek.rb`)

- `convert` splits the number into groups. Trillions, billions and millions come from `SCALES`, then thousands, then a final group below 1000. Each group is rendered by `below_thousand(n, gender)`.
- **Grammatical gender drives most of the logic.** Each group's multiplier agrees with the noun that follows it:
  - The scale nouns εκατομμύριο, δισεκατομμύριο and τρισεκατομμύριο are neuter, so their multipliers are always neuter (`τρία εκατομμύρια`).
  - χιλιάδες is feminine, so the thousands multiplier is always feminine (`τρεις χιλιάδες`, `τριακόσιες χιλιάδες`, `είκοσι μία χιλιάδες`).
  - The `gender:` option only affects the last group below 1000 and a bare 1000 (`χίλια`, `χίλιοι`, `χίλιες`).
- Below 20, only 1, 3, 4, 13 and 14 change with gender (`GENDER_FORMS`). Hundreds from 200 to 900 and χίλι- are stored as stems, and `ENDINGS` adds `-α`, `-οι` or `-ες`.
- 100 is `εκατό` on its own and `εκατόν` when more follows. It does not change with gender.
- **Decimals** go through `decimal_words`, which reads them as `<integer part> κόμμα <leading μηδέν per leading zero> <fraction as an integer>` (`3.05` → `τρία κόμμα μηδέν πέντε`). Both parts get the requested gender. There are two entry points:
  - `convert_decimal(whole, fraction_digits, negative:, gender:)` is public. It reads the fraction digits exactly as written, trailing zeros included (`1, "50"` → `κόμμα πενήντα`). It takes a separate `negative:` flag because `-0,5` has a whole part of 0, which can't carry a sign.
  - `convert` turns every non-Integer into an exact `Rational`, then the private `decimal_words` derives the minimal digit string and calls `convert_decimal`. A Float is converted through `Float#to_s`, so it reads as it prints (`0.1`, not its binary value). A numeric value never has trailing zeros.

- **Money**: `convert_money(amount)` multiplies the exact `Rational` by 100 and splits it into euros and cents (`2.5` → `δύο ευρώ και πενήντα λεπτά`). Both ευρώ (indeclinable) and λεπτό/λεπτά are neuter, so it takes no `gender:`. It raises rather than rounds when there are fractions of a cent. Note that this includes Float noise like `0.1 + 0.2`.
- The private `exact(number)` is the single place that validates numeric input and converts it to an exact `Rational`. `convert` and `convert_money` both rely on it.
- **Text input and notation.** Numeric arguments are always values in C notation (`1.234` is one point two three four), and `notation:` has no effect on them. Strings go through the private `parse_written`, which matches `WRITTEN[notation]` and returns `[negative, whole, fraction digits]`. `:c` means a decimal point and no thousands separator. `:greek` means periods group thousands in exact threes, and a comma marks decimals. A `notation:` of `nil` falls back to `default_notation`, which uses the `Num2Greek.default_notation=` setting (a Symbol, or a callable checked on every call) or, when that is unset, `notation_from_locale`: the first set variable of `LC_ALL`, `LC_NUMERIC`, `LANG` (POSIX order), where `el*` gives `:greek` and anything else, including no locale, gives `:c`. `convert` sends string decimals to `convert_decimal` with the digits as written (`"1.50"` → `πενήντα`). `convert_money` uses `written_value` to get an exact `Rational`, so cents are by value (`"2.5"` and `"2.50"` → `πενήντα λεπτά`). Because the default depends on the environment, tests pass an explicit `notation:` or `env:`, except `test_string_uses_locale_by_default`, which sets `ENV` and restores it. Tests that set `default_notation` must reset it to `nil` (see `with_default_notation`).
- Every result is a new, unfrozen String. Words come from frozen constants, so a bare constant must be `dup`ed before it's returned (see the zero case in `integer_words`).

## Command-line tool

`exe/num2greek` is a thin wrapper around `Num2Greek::CLI` in `lib/num2greek/cli.rb`. `lib/num2greek.rb` does not load the CLI, so the library never pulls in `optparse`. The CLI takes its streams as arguments, and `test/cli_test.rb` tests it with `StringIO` instead of starting a process. Arguments that look like numbers are separated out before `OptionParser` runs, because it would otherwise reject `-5` as an unknown option. All parsing happens in the library: the CLI passes each argument as a String to `convert` or `convert_money` with its notation. `CLI::NUMBER_LIKE` is deliberately loose, and only decides what to keep away from `OptionParser`. `-n/--notation` overrides the default, which comes from `Num2Greek.notation_from_locale(env)`. `CLI.start` takes `env:` (default `ENV`) so tests can pick a locale, and `run_cli` in `test/cli_test.rb` defaults to a Greek one. Combining `--money` with `--gender` is a usage error (exit code 2), because money words are always neuter. The gemspec's `bindir`/`executables` point at `exe/`.

## Rails integration

There's no runtime dependency on Rails. The last line of `lib/num2greek.rb` requires `lib/num2greek/railtie.rb` only if `Rails::Railtie` is already defined. That's the case in a Rails app, because `config/application.rb` loads Rails before `Bundler.require`. The Railtie does two things:
- It sets `Num2Greek.default_notation` to a lambda over `I18n.locale`, so text follows the request's language, not the server's `LANG`. `I18n.locale` is per thread, which keeps this safe under Puma.
- It includes `Num2Greek::Helper` (`lib/num2greek/helper.rb`) into ActionView. `number_to_greek_words` and `number_to_greek_money` return `nil` for `nil` and blank strings, and otherwise delegate to the library.

`test/rails/railtie_test.rb` boots a minimal Rails app, so the `test:rails` task runs it in a separate process: the app's boot changes `default_notation` for the whole process. The `test` task deliberately matches only `test/*_test.rb`.

## CI and releases

- `.github/workflows/ci.yml` has a `lint` job (RuboCop, on the newest Ruby) and a `test` job that runs `rake test test:rails` and `gem build` on Ruby 3.1–4.0 for pushes to `main` and pull requests. The lowest Ruby in the matrix should match `required_ruby_version` in the gemspec. Change them together. There is no `Gemfile.lock` (it's gitignored), so CI resolves gems fresh, and `railties ">= 7.1"` picks a Rails version that suits each Ruby.
- `.github/workflows/release.yml` publishes to RubyGems.org. **Automatic publishing is disabled:** the user doesn't want to publish yet. The workflow has no `push` trigger, so pushing a `v*` tag publishes nothing. It runs only when started by hand (`workflow_dispatch`) with a tag selected. Don't re-enable the tag trigger or start the workflow unless the user asks. GitHub runs the workflow file from the tagged commit, so a tag on an older commit that still has the trigger would publish. The workflow fails unless the tag equals `v` + `Num2Greek::VERSION`, then runs the tests and `rubygems/release-gem` (Bundler's `rake release`, from `bundler/gem_tasks` in the Rakefile). It uses trusted publishing through the `release` environment, and has no API key.
- `.github/dependabot.yml` checks actions and gems weekly.

## Style

RuboCop is configured in `.rubocop.yml`. Strings use double quotes. `TargetRubyVersion` matches the gemspec's `required_ruby_version`. The Metrics limits are raised just above the current largest methods, and test files are exempt from the size limits. Don't raise a limit to fit new code without a reason. If a test expects several lines of command output, write them as a `<<~OUT` heredoc.

## Documentation

`README.md` (English) and `README.el.md` (Greek) are translations of each other. Change both together, and keep their code blocks identical. `CHANGELOG.md` follows Keep a Changelog. Add user-visible changes under `[Unreleased]`. When tagging a version, rename that section to the version and date, and update the compare links at the bottom. The gem isn't on RubyGems, so the Installation section pins a git tag (`tag: "v0.4.0"`). Update that tag in both READMEs when you tag a new version.

## Spelling conventions

The library uses the standard forms `επτά`, `οκτώ`, `εννέα`, `δεκαεννέα` and `εννιακόσια`, not the colloquial `εφτά`, `οχτώ` or `εννιά`. Keep accents exact: the one-syllable `τρεις` has no accent, but `δεκατρείς` does. Source files contain Greek text, so keep the `# frozen_string_literal: true` header and UTF-8 encoding.
