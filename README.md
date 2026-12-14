# num2greek

Convert integers to Modern Greek number words.

```ruby
require "num2greek"

Num2Greek.convert(1984)                      # => "χίλια εννιακόσια ογδόντα τέσσερα"
Num2Greek.convert(21_000)                    # => "είκοσι μία χιλιάδες"
Num2Greek.convert(204, gender: :masculine)   # => "διακόσιοι τέσσερις"
Num2Greek.convert(-5)                        # => "μείον πέντε"
Num2Greek.convert(3.05)                      # => "τρία κόμμα μηδέν πέντε"
Num2Greek.convert(Rational(1, 4))            # => "μηδέν κόμμα είκοσι πέντε"
```

Supports |n| ≤ 999,999,999,999,999 and up to 15 significant decimal digits. Decimals are accepted as Float, Rational or BigDecimal, and must have a finite decimal expansion (`Rational(1, 3)` raises `ArgumentError`). `gender:` is `:neuter` (default), `:masculine` or `:feminine`.

## Command line

```sh
$ num2greek 1984 -5
χίλια εννιακόσια ογδόντα τέσσερα
μείον πέντε
$ num2greek -g feminine 21
είκοσι μία
$ echo "13 300" | num2greek
δεκατρία
τριακόσια
```

Numbers use Greek notation: periods group thousands and a comma marks decimals (`1.234,56`). Trailing zeros after the comma are dropped, so `1,50` reads as `ένα κόμμα πέντε`. It prints one line per number and reads standard input when no numbers are given. It exits with 1 if any number is invalid or out of range, and with 2 for a bad option.

## Development

```sh
bundle install
bundle exec rake
```
