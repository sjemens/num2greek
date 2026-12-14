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
Num2Greek.convert_decimal(1, "50")           # => "ένα κόμμα πενήντα"
Num2Greek.convert_money(2.5)                 # => "δύο ευρώ και πενήντα λεπτά"
Num2Greek.convert_money(0.01)                # => "ένα λεπτό"
```

Supports |n| ≤ 999,999,999,999,999 and up to 15 significant decimal digits. Decimals are accepted as Float, Rational or BigDecimal, and must have a finite decimal expansion (`Rational(1, 3)` raises `ArgumentError`). A number has no written form, so `convert(1.50)` reads as `1.5`. To keep the digits as written, trailing zeros included, pass the integer part and the fraction digits to `convert_decimal` (it also takes `negative:` and `gender:`). `gender:` is `:neuter` (default), `:masculine` or `:feminine`.

`convert_money` reads amounts in euros with two-digit cents. It leaves out zero euros when there are cents, and zero cents entirely. Fractions of a cent raise `ArgumentError` rather than being rounded.

## Command line

```sh
$ num2greek 1984 -5
χίλια εννιακόσια ογδόντα τέσσερα
μείον πέντε
$ num2greek -g feminine 21
είκοσι μία
$ num2greek --money 2,5 0,01
δύο ευρώ και πενήντα λεπτά
ένα λεπτό
$ echo "13 300" | num2greek
δεκατρία
τριακόσια
```

Numbers use Greek notation: periods group thousands and a comma marks decimals (`1.234,56`). Digits after the comma are read as written, so `1,50` reads as `ένα κόμμα πενήντα`. With `-m`/`--money` it reads amounts in euros instead (it can't be combined with `--gender`). It prints one line per number and reads standard input when no numbers are given. It exits with 1 if any number is invalid or out of range, and with 2 for a bad option.

## Development

```sh
bundle install
bundle exec rake
```
