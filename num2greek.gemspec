# frozen_string_literal: true

require_relative "lib/num2greek/version"

Gem::Specification.new do |spec|
  spec.name = "num2greek"
  spec.version = Num2Greek::VERSION
  spec.summary = "Convert numbers to Modern Greek words"
  spec.license = "MIT"
  spec.homepage = "https://github.com/sjemens/num2greek"
  spec.authors = ["Asterios Dimitriou"]
  spec.email = ["asterios@pci.gr"]
  spec.required_ruby_version = ">= 3.1"
  spec.files = Dir["lib/**/*.rb", "exe/*", "README.md", "README.el.md", "CHANGELOG.md", "LICENSE"]
  spec.bindir = "exe"
  spec.executables = ["num2greek"]
  spec.require_paths = ["lib"]
  spec.metadata["changelog_uri"] = "https://github.com/sjemens/num2greek/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"
end
