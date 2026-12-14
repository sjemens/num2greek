# frozen_string_literal: true

require "bundler/gem_tasks" # build, install and release (used by the release workflow)
require "rake/testtask"
require "rubocop/rake_task"

RuboCop::RakeTask.new

Rake::TestTask.new(:test) do |t|
  t.libs << "lib" << "test"
  t.test_files = FileList["test/*_test.rb"]
end

namespace :test do
  # A separate process: booting Rails changes global state of the library.
  Rake::TestTask.new(:rails) do |t|
    t.libs << "lib"
    t.test_files = FileList["test/rails/*_test.rb"]
  end
end

task default: %i[test test:rails rubocop]
