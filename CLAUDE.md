# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

`num2greek` is a Ruby gem with no runtime dependencies. It converts integers to Modern Greek number words. The public API is a single method:

```ruby
Num2Greek.convert(number, gender: :neuter)  # :neuter | :masculine | :feminine
```

It accepts Integers, plus Floats, Rationals and BigDecimals that have a finite decimal expansion. It supports |n| ≤ 10^15 − 1 (`Num2Greek::MAX`), with at most 15 significant digits after the decimal point. Negative numbers get the prefix `μείον`. A non-number, a non-terminating fraction, NaN or Infinity, or an unknown gender raises `ArgumentError`. A number out of range raises `RangeError`.

## Commands

```sh
bundle install
bundle exec rake                                                    # run all tests (default task)
bundle exec ruby -Itest test/num2greek_test.rb -n test_gender       # run one test
bundle exec ruby -Itest test/num2greek_test.rb -n /thousand/        # run tests matching a pattern
exe/num2greek -g feminine 21                                        # run the command-line tool from the checkout
```

Tests use Minitest. `bigdecimal` is in the Gemfile only because the tests use it (it is no longer a default gem in Ruby 3.4). The library must not require it. A good way to check a change is to add `assert_greek "expected words", number` cases to `test/num2greek_test.rb`.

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
- The private `exact(number)` is the single place that validates input and converts it to an exact `Rational`. `convert` and `convert_money` both rely on it.

## Command-line tool

`exe/num2greek` is a thin wrapper around `Num2Greek::CLI` in `lib/num2greek/cli.rb`. `lib/num2greek.rb` does not load the CLI, so the library never pulls in `optparse`. The CLI takes its streams as arguments, and `test/cli_test.rb` tests it with `StringIO` instead of starting a process. Arguments that look like numbers are separated out before `OptionParser` runs, because it would otherwise reject `-5` as an unknown option. `CLI::NUMBER` also accepts the Greek thousands separator, a period, only in exact groups of three (`1.000.000`), and the periods are stripped before `Integer()`. A Greek decimal comma may follow (`1.234,56`). `CLI#words` sends decimals to `convert_decimal` with the digits as typed, so `1,50` reads `πενήντα` and `1,000` reads `κόμμα μηδέν μηδέν μηδέν`. They never go through a Float or a Rational. With `--money`, `CLI#words` turns the input into an exact `Rational` for `convert_money`, so cents are by value: `2,5` and `2,50` both read `πενήντα λεπτά`, and `1,500` is a valid amount. Combining `--money` with `--gender` is a usage error (exit code 2), because money words are always neuter. The gemspec's `bindir`/`executables` point at `exe/`.

## Spelling conventions

The library uses the standard forms `επτά`, `οκτώ`, `εννέα`, `δεκαεννέα` and `εννιακόσια`, not the colloquial `εφτά`, `οχτώ` or `εννιά`. Keep accents exact: the one-syllable `τρεις` has no accent, but `δεκατρείς` does. Source files contain Greek text, so keep the `# frozen_string_literal: true` header and UTF-8 encoding.
