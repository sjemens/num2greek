# frozen_string_literal: true

require "optparse"
require_relative "../num2greek"

module Num2Greek
  # Command-line interface used by exe/num2greek.
  #
  # Prints one line of Greek words per number. Numbers come from the
  # arguments, or one or more per line from standard input when there are none.
  class CLI
    # Anything that starts like a number, in either notation. It only keeps
    # numbers such as -5 away from OptionParser; the library validates them.
    NUMBER_LIKE = /\A[+-]?\d[\d.,_]*\z/

    def self.start(argv = ARGV, stdin: $stdin, stdout: $stdout, stderr: $stderr, env: ENV)
      new(stdin: stdin, stdout: stdout, stderr: stderr, env: env).run(argv)
    end

    def initialize(stdin:, stdout:, stderr:, env:)
      @stdin = stdin
      @stdout = stdout
      @stderr = stderr
      @notation = Num2Greek.notation_from_locale(env)
      @gender = :neuter
      @gender_given = false
      @money = false
    end

    # Returns the exit status: 0 on success, 1 if any number failed, 2 on bad options.
    def run(argv)
      # OptionParser would read negative numbers such as -5 as options.
      numbers, options = argv.partition { |arg| arg.match?(NUMBER_LIKE) }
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
      words = if @money
                Num2Greek.convert_money(arg, notation: @notation)
              else
                Num2Greek.convert(arg, gender: @gender, notation: @notation)
              end
      @stdout.puts words
      true
    rescue ArgumentError, RangeError => e
      @stderr.puts "num2greek: #{e.message}"
      false
    end

    def parser
      @parser ||= OptionParser.new do |opts|
        opts.banner = "Usage: num2greek [-n NOTATION] [-g GENDER | -m] [NUMBER...]"
        opts.separator ""
        opts.separator "Reads numbers from standard input when none are given."
        opts.separator "Digits after the decimal mark are read as written, trailing zeros included."
        opts.separator ""
        opts.on("-n", "--notation NOTATION", Num2Greek::NOTATIONS,
                "c: 1234.5, greek: 1.234,5 (default: greek in a Greek",
                "locale (LC_ALL, LC_NUMERIC, LANG), otherwise c; now #{@notation})") do |n|
          @notation = n
        end
        opts.on("-g", "--gender GENDER", Num2Greek::GENDERS,
                "neuter (default), masculine or feminine") do |g|
          @gender = g
          @gender_given = true
        end
        opts.on("-m", "--money", "Read numbers as euros and cents: 2.5 => δύο ευρώ και πενήντα λεπτά") do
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
