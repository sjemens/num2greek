# num2greek

Convert integers to Modern Greek number words.

```ruby
require "num2greek"

Num2Greek.convert(1984)                      # => "χίλια εννιακόσια ογδόντα τέσσερα"
Num2Greek.convert(21_000)                    # => "είκοσι μία χιλιάδες"
Num2Greek.convert(204, gender: :masculine)   # => "διακόσιοι τέσσερις"
Num2Greek.convert(-5)                        # => "μείον πέντε"
```

Supports |n| ≤ 999,999,999,999,999. `gender:` is `:neuter` (default), `:masculine` or `:feminine`.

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

Thousands may be grouped with periods, as in Greek (`1.000.000`). Commas and decimals are rejected. It prints one line per number and reads standard input when no numbers are given. It exits with 1 if any number is invalid or out of range, and with 2 for a bad option.

## Development

```sh
bundle install
bundle exec rake
```
