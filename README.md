# num2greek

**English** | [Ελληνικά](README.el.md)

Convert numbers to Modern Greek words.

## Installation

The gem is not published on RubyGems.org yet, so install it from GitHub with Bundler. This works the same in a Rails app and in any other project with a Gemfile:

```ruby
# Gemfile
gem "num2greek", github: "sjemens/num2greek", tag: "v0.4.0"
```

Then run `bundle install`. Or let Bundler add the line for you (`--ref` takes a tag):

```sh
bundle add num2greek --github sjemens/num2greek --ref v0.4.0
```

Pinning a tag keeps you on a tested version; use `branch: "main"` instead to follow the latest code. The `num2greek` command is then available as `bundle exec num2greek`.

## Usage

```ruby
require "num2greek"

Num2Greek.convert(1984)                      # => "χίλια εννιακόσια ογδόντα τέσσερα"
Num2Greek.convert(21_000)                    # => "είκοσι μία χιλιάδες"
Num2Greek.convert(204, gender: :masculine)   # => "διακόσιοι τέσσερις"
Num2Greek.convert(-5)                        # => "μείον πέντε"
Num2Greek.convert(3.05)                      # => "τρία κόμμα μηδέν πέντε"
Num2Greek.convert(Rational(1, 4))            # => "μηδέν κόμμα είκοσι πέντε"
Num2Greek.convert("1.234", notation: :c)     # => "ένα κόμμα διακόσια τριάντα τέσσερα"
Num2Greek.convert("1.234", notation: :greek) # => "χίλια διακόσια τριάντα τέσσερα"
Num2Greek.convert("1.50", notation: :c)      # => "ένα κόμμα πενήντα"
Num2Greek.convert_decimal(1, "50")           # => "ένα κόμμα πενήντα"
Num2Greek.convert_money(2.5)                 # => "δύο ευρώ και πενήντα λεπτά"
Num2Greek.convert_money(0.01)                # => "ένα λεπτό"
```

Supports |n| ≤ 999,999,999,999,999 and up to 15 significant decimal digits. Decimals are accepted as Float, Rational or BigDecimal, and must have a finite decimal expansion (`Rational(1, 3)` raises `ArgumentError`). `gender:` is `:neuter` (default), `:masculine` or `:feminine`.

### Numbers as text

Numeric arguments are values, read in the usual programming notation, so `1.234` is one point two three four. A String is read in one of two notations:

| `notation:` | Decimal mark | Thousands separator | Example |
|---|---|---|---|
| `:c` | period | none | `1234.5` |
| `:greek` | comma | period, in groups of three | `1.234,5` |

Underscores between digits (`1_234`) work in both. Without `notation:`, it is taken from the locale: the first of `LC_ALL`, `LC_NUMERIC` and `LANG` that is set. A Greek locale (`el_GR`, `el_CY`, ...) gives `:greek`, and anything else gives `:c`. `Num2Greek.notation_from_locale` returns the notation it would pick. To use something else, set `Num2Greek.default_notation` to `:c`, `:greek`, or a callable that returns one; `nil` goes back to the environment.

Text keeps its fractional digits as written, trailing zeros included, so `"1.50"` reads `ένα κόμμα πενήντα`. A number has no written form, so `convert(1.50)` reads as `1.5`. `convert_decimal` takes the integer part and the fraction digits directly (it also takes `negative:` and `gender:`).

`convert_money` reads amounts in euros with two-digit cents. It leaves out zero euros when there are cents, and zero cents entirely. Fractions of a cent raise `ArgumentError` rather than being rounded. It also accepts a String, read in the same notations, with an optional `notation:`.

## Rails

Install the gem as shown under [Installation](#installation), then restart the app. It hooks into Rails on its own:

- Text without `notation:` follows `I18n.locale`, the language of the current request, instead of the server's environment: a Greek locale (`:el`, `:"el-GR"`, ...) gives `:greek`, any other gives `:c`. To use the environment instead, set `Num2Greek.default_notation = nil` in an initializer; to fix one notation, set it to `:c` or `:greek`.
- Views get two helpers, which take the same options as `convert` and `convert_money`:

```erb
<%= number_to_greek_words(invoice.quantity, gender: :feminine) %>
<%= number_to_greek_money(invoice.total) %>
```

Like Rails' own number helpers, they return `nil` for `nil`, and also for a blank string such as an empty form field. Invalid input raises. Outside Rails, `include Num2Greek::Helper` to get them.

## Command line

```sh
$ num2greek 1984 -5
χίλια εννιακόσια ογδόντα τέσσερα
μείον πέντε
$ num2greek -g feminine 21
είκοσι μία
$ num2greek -n c 1.234 1.50
ένα κόμμα διακόσια τριάντα τέσσερα
ένα κόμμα πενήντα
$ num2greek -n greek 1.234 1,50
χίλια διακόσια τριάντα τέσσερα
ένα κόμμα πενήντα
$ num2greek -n c --money 2.5 0.01
δύο ευρώ και πενήντα λεπτά
ένα λεπτό
$ echo "13 300" | num2greek
δεκατρία
τριακόσια
```

Numbers are read in the notation from `-n`/`--notation` (`c` or `greek`), which defaults to the one the locale picks, as above. Digits after the decimal mark are read as written. With `-m`/`--money` it reads amounts in euros instead (it can't be combined with `--gender`). It prints one line per number and reads standard input when no numbers are given. It exits with 1 if any number is invalid or out of range, and with 2 for a bad option.

## Development

```sh
bundle install
bundle exec rake              # all tests
bundle exec rake test:rails   # only the Rails integration tests
```
