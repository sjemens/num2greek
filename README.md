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

## Development

```sh
bundle install
bundle exec rake
```
