# frozen_string_literal: true

require "optparse"
require_relative "../num2greek"

module Num2Greek
  # Command-line interface used by exe/num2greek.
  #
  # Prints one line of Greek words per number. Numbers come from the
  # arguments, or one or more per line from standard input when there are none.
  class CLI
    # Plain digits (optionally with underscores), or digits grouped in threes
    # with the Greek thousands separator, a period: 1.000.000
    NUMBER = /\A[+-]?(?:\d[\d_]*|\d{1,3}(?:\.\d{3})+)\z/

    def self.start(argv = ARGV, stdin: $stdin, stdout: $stdout, stderr: $stderr)
      new(stdin: stdin, stdout: stdout, stderr: stderr).run(argv)
    end

    def initialize(stdin:, stdout:, stderr:)
      @stdin = stdin
      @stdout = stdout
      @stderr = stderr
      @gender = :neuter
    end

    # Returns the exit status: 0 on success, 1 if any number failed, 2 on bad options.
    def run(argv)
      # OptionParser would read negative numbers such as -5 as options.
      numbers, options = argv.partition { |arg| arg.match?(NUMBER) }
      numbers.concat(parser.parse(options))
      numbers = @stdin.each_line.flat_map(&:split) if numbers.empty?

      numbers.map { |arg| print_words(arg) }.all? ? 0 : 1
    rescue OptionParser::ParseError => e
      @stderr.puts "num2greek: #{e.message}", parser.banner
      2
    end

    private

    def print_words(arg)
      raise ArgumentError, "invalid number: #{arg}" unless arg.match?(NUMBER)

      @stdout.puts Num2Greek.convert(Integer(arg.delete("."), 10), gender: @gender)
      true
    rescue ArgumentError, RangeError => e
      @stderr.puts "num2greek: #{e.message}"
      false
    end

    def parser
      @parser ||= OptionParser.new do |opts|
        opts.banner = "Usage: num2greek [-g GENDER] [NUMBER...]"
        opts.separator ""
        opts.separator "Reads numbers from standard input when none are given."
        opts.separator "Thousands may be grouped with periods, as in Greek: 1.000.000"
        opts.separator ""
        opts.on("-g", "--gender GENDER", Num2Greek::GENDERS,
                "neuter (default), masculine or feminine") { |g| @gender = g }
        opts.on("-v", "--version", "Print the version") do
          @stdout.puts Num2Greek::VERSION
          exit
        end
        opts.on("-h", "--help", "Print this help") do
          @stdout.puts opts
          exit
        end
      end
    end
  end
end
