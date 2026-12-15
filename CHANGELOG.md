# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
The gem is not published on RubyGems.org yet; versions are git tags.

## [Unreleased]

### Added

- Installation instructions for Bundler's git source, in both READMEs.
- This changelog.

### Changed

- CI and release workflows use `actions/checkout@v7`.

### Fixed

- Loading the gem in a Rails app no longer prints a "circular require
  considered harmful" warning when Ruby warnings are on.

## [0.4.0] - 2026-12-15

### Added

- Rails integration, loaded automatically when Rails is present:
  - Text without `notation:` follows `I18n.locale` (the current request's
    language) instead of the server's environment.
  - View helpers `number_to_greek_words` and `number_to_greek_money`, which
    return `nil` for `nil` and blank strings.
- `Num2Greek.default_notation=` to choose where the default notation for text
  comes from (`:c`, `:greek`, a callable, or `nil` for the environment).
- `Num2Greek.notation_for_locale`.
- Gem homepage pointing to the GitHub repository.
- GitHub Actions: CI on Ruby 3.1–4.0, RuboCop, and Dependabot updates. A
  release workflow exists but publishing is disabled; it runs only when
  started by hand.
- RuboCop configuration.

### Changed

- Publishing the gem requires multi-factor authentication
  (`rubygems_mfa_required`).

### Fixed

- `Num2Greek.convert(0)` returned a frozen string, so modifying the result
  raised `FrozenError`. Every result is now a new string.

## [0.3.1] - 2026-12-15

### Added

- Greek README (`README.el.md`), linked from the English one.

## [0.3.0] - 2026-12-15

### Added

- `convert` and `convert_money` accept numbers written as text, in one of two
  notations: `:c` (`1234.5`) or `:greek` (`1.234,5`), chosen with
  `notation:`.
- `Num2Greek.notation_from_locale`, which picks the notation from `LC_ALL`,
  `LC_NUMERIC` or `LANG`: Greek locales give `:greek`, anything else `:c`.
- `-n`/`--notation` option for the `num2greek` command.

### Changed

- **Breaking:** the `num2greek` command now reads numbers in the notation of
  the locale (or `--notation`) instead of always in Greek notation. Under a
  non-Greek locale, `1.234` now means one point two three four.

## [0.2.0] - 2026-12-14

First tagged version.

### Added

- `Num2Greek.convert` for integers up to 999 trillion, negatives, and the
  three grammatical genders (`gender:`).
- Decimals: Floats, Rationals and BigDecimals read with `κόμμα`.
- `Num2Greek.convert_decimal`, which keeps fraction digits as written,
  trailing zeros included.
- `Num2Greek.convert_money` for amounts in euros and cents.
- `num2greek` command, reading numbers from arguments or standard input, with
  `--gender` and `--money` options, in Greek notation (`1.234,56`).
- MIT license.

[Unreleased]: https://github.com/sjemens/num2greek/compare/v0.4.0...HEAD
[0.4.0]: https://github.com/sjemens/num2greek/compare/v0.3.1...v0.4.0
[0.3.1]: https://github.com/sjemens/num2greek/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/sjemens/num2greek/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/sjemens/num2greek/releases/tag/v0.2.0
