# frozen_string_literal: true

require_relative "test_helper"
require "num2greek/cli"
require "stringio"

class CLITest < Minitest::Test
  def run_cli(*argv, input: "")
    stdout = StringIO.new
    stderr = StringIO.new
    status = Num2Greek::CLI.start(argv, stdin: StringIO.new(input), stdout: stdout, stderr: stderr)
    [status, stdout.string, stderr.string]
  end

  def test_numbers_from_arguments
    assert_equal [0, "δεκατρία\nχίλια\n", ""], run_cli("13", "1000")
  end

  def test_gender_option
    assert_equal [0, "δεκατρείς\nμείον μία\n", ""], run_cli("-g", "feminine", "13", "-1")
    assert_equal [0, "ένας\n", ""], run_cli("1", "--gender=masculine")
  end

  def test_negative_numbers_are_not_options
    assert_equal [0, "μείον πέντε\n", ""], run_cli("-5")
  end

  def test_greek_thousands_separator
    assert_equal [0, "χίλια\nένα εκατομμύριο\nμείον δώδεκα χιλιάδες τριακόσια σαράντα πέντε\n", ""],
                 run_cli("1.000", "1.000.000", "-12.345")
  end

  def test_decimal_comma
    assert_equal [0, "ένα κόμμα πέντε\nμείον μηδέν κόμμα μηδέν πέντε\nχίλια διακόσια τριάντα τέσσερα κόμμα πενήντα έξι\n", ""],
                 run_cli("1,5", "-0,05", "1.234,56")
    assert_equal [0, "μία κόμμα τρεις\n", ""], run_cli("-g", "feminine", "1,3")
  end

  def test_fraction_digits_are_read_as_written
    assert_equal [0, "ένα κόμμα πενήντα\nένα κόμμα μηδέν μηδέν μηδέν\nμηδέν κόμμα μηδέν πενήντα\nμείον μηδέν κόμμα πέντε\n", ""],
                 run_cli("1,50", "1,000", "0,050", "-0,5")
  end

  def test_too_many_decimal_digits
    status, _, err = run_cli("0,1234567890123456")
    assert_equal 1, status
    assert_match "too many decimal digits", err
  end

  def test_malformed_numbers_are_invalid
    status, out, err = run_cli("1.5", "1.0000", "1000.000", ".000", "1.", "1,", ",5", "1,5,5", "1,5.000", "1.000_000")
    assert_equal 1, status
    assert_empty out
    assert_equal 10, err.lines.count { |line| line.include?("invalid number") }
  end

  def test_money
    assert_equal [0, "ένα ευρώ\nδύο ευρώ και πενήντα λεπτά\nχίλια διακόσια ευρώ και πέντε λεπτά\nμείον πενήντα λεπτά\n", ""],
                 run_cli("--money", "1", "2,5", "1.200,05", "-0,50")
    assert_equal [0, "ένα λεπτό\n", ""], run_cli("0,01", "-m")
  end

  def test_money_from_stdin
    assert_equal [0, "τρία ευρώ\nενενήντα εννέα λεπτά\n", ""], run_cli("-m", input: "3,00 0,99\n")
  end

  def test_money_rejects_fractions_of_a_cent
    status, out, err = run_cli("-m", "1,005", "2")
    assert_equal 1, status
    assert_equal "δύο ευρώ\n", out
    assert_equal "num2greek: 1,005 has fractions of a cent\n", err
  end

  def test_money_with_gender_is_an_error
    status, out, err = run_cli("-m", "-g", "feminine", "1")
    assert_equal 2, status
    assert_empty out
    assert_match "--gender cannot be used with --money", err
  end

  def test_numbers_from_stdin
    assert_equal [0, "ένα\nδύο\nτρία\n", ""], run_cli(input: "1 2\n3\n")
  end

  def test_invalid_number_continues_and_fails
    status, out, err = run_cli("abc", "1_000", "1e3", "2")
    assert_equal 1, status
    assert_equal "χίλια\nδύο\n", out
    assert_match "invalid number: abc", err
    assert_match "invalid number: 1e3", err
  end

  def test_out_of_range
    status, _, err = run_cli((10**15).to_s)
    assert_equal 1, status
    assert_match "out of range", err
  end

  def test_bad_option
    status, out, err = run_cli("-g", "plural", "1")
    assert_equal 2, status
    assert_empty out
    assert_match "invalid argument", err
  end
end
