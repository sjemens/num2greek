# frozen_string_literal: true

source "https://rubygems.org"

gemspec

gem "bigdecimal" # used by tests only; the library does not require it
gem "minitest", "~> 5.25"
gem "railties", ">= 7.1" # Rails integration tests only; not a dependency of the gem
gem "rake", "~> 13.0"
gem "rubocop", "~> 1.93", require: false
gem "rubocop-minitest", require: false
gem "rubocop-rake", require: false
# Rails needs time zone data, which Windows doesn't ship. install_if rather than
# platforms: :windows, which older Bundler versions don't recognize.
gem "tzinfo-data", install_if: Gem.win_platform?
