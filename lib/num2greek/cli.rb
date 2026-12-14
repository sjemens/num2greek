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
    # with the Greek thousands separator, a period: 1.000.000. A Greek decimal
    # comma and fractional digits may follow: 1.234,56
    NUMBER = /\A[+-]?(?:\d[\d_]*|\d{1,3}(?:\.\d{3})+)(?:,\d+)?\z/

    def self.start(argv = ARGV, stdin: $stdin, stdout: $stdout, stderr: $stderr)
      new(stdin: stdin, stdout: stdout, stderr: stderr).run(argv)
    end

    def initialize(stdin:, stdout:, stderr:)
      @stdin = stdin
      @stdout = stdout
      @stderr = stderr
      @gender = :neuter
      @gender_given = false
      @money = false
    end

    # Returns the exit status: 0 on success, 1 if any number failed, 2 on bad options.
    def run(argv)
      # OptionParser would read negative numbers such as -5 as options.
      numbers, options = argv.partition { |arg| arg.match?(NUMBER) }
      numbers.concat(parser.parse(options))
      # Money words are always neuter, so a gender would be silently ignored.
      raise OptionParser::ParseError, "--gender cannot be used with --money" if @money && @gender_given

      numbers = @stdin.each_line.flat_map(&:split) if numbers.empty?

      numbers.map { |arg| print_words(arg) }.all? ? 0 : 1
    rescue OptionParser::ParseError => e
      @stderr.puts "num2greek: #{e.message}", parser.banner
      2
    end

    private

    def print_words(arg)
      raise ArgumentError, "invalid number: #{arg}" unless arg.match?(NUMBER)

      @stdout.puts words(arg)
      true
    rescue ArgumentError, RangeError => e
      @stderr.puts "num2greek: #{e.message}"
      false
    end

    # Decimals keep their fractional digits as written, so 1,50 reads πενήντα.
    def words(arg)
      whole, fraction = arg.delete(".").split(",")
      return money_words(arg, Rational("#{whole}.#{fraction || 0}")) if @money
      return Num2Greek.convert(Integer(whole, 10), gender: @gender) unless fraction

      Num2Greek.convert_decimal(Integer(whole, 10).abs, fraction, negative: whole.start_with?("-"), gender: @gender)
    end

    def money_words(arg, amount)
      Num2Greek.convert_money(amount)
    rescue ArgumentError
      # The library reports the Rational (201/200); show the input as typed.
      raise ArgumentError, "#{arg} has fractions of a cent"
    end

    def parser
      @parser ||= OptionParser.new do |opts|
        opts.banner = "Usage: num2greek [-g GENDER | -m] [NUMBER...]"
        opts.separator ""
        opts.separator "Reads numbers from standard input when none are given."
        opts.separator "Numbers use Greek notation: periods group thousands and a comma"
        opts.separator "marks decimals, as in 1.234,56"
        opts.separator ""
        opts.on("-g", "--gender GENDER", Num2Greek::GENDERS,
                "neuter (default), masculine or feminine") do |g|
          @gender = g
          @gender_given = true
        end
        opts.on("-m", "--money", "Read numbers as euros and cents: 2,5 => δύο ευρώ και πενήντα λεπτά") do
          @money = true
        end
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
