# frozen_string_literal: true

require_relative "test_helper"
require "bigdecimal"

class Num2GreekTest < Minitest::Test
  def assert_greek(expected, number, **opts)
    assert_equal expected, Num2Greek.convert(number, **opts)
  end

  def test_units_and_teens
    assert_greek "μηδέν", 0
    assert_greek "ένα", 1
    assert_greek "έντεκα", 11
    assert_greek "δεκατέσσερα", 14
    assert_greek "δεκαεννέα", 19
  end

  def test_tens
    assert_greek "είκοσι", 20
    assert_greek "είκοσι ένα", 21
    assert_greek "ενενήντα εννέα", 99
  end

  def test_hundreds
    assert_greek "εκατό", 100
    assert_greek "εκατόν ένα", 101
    assert_greek "εκατόν είκοσι τρία", 123
    assert_greek "διακόσια", 200
    assert_greek "εννιακόσια ενενήντα εννέα", 999
  end

  def test_thousands
    assert_greek "χίλια", 1000
    assert_greek "χίλια ένα", 1001
    assert_greek "χίλια εννιακόσια ογδόντα τέσσερα", 1984
    assert_greek "δύο χιλιάδες", 2000
    assert_greek "τρεις χιλιάδες τρία", 3003
    assert_greek "δεκατέσσερις χιλιάδες", 14_000
    assert_greek "είκοσι μία χιλιάδες", 21_000
    assert_greek "εκατόν μία χιλιάδες", 101_000
    assert_greek "τριακόσιες χιλιάδες", 300_000
  end

  def test_millions_and_above
    assert_greek "ένα εκατομμύριο", 1_000_000
    assert_greek "τρία εκατομμύρια τετρακόσιες χιλιάδες", 3_400_000
    assert_greek "διακόσια εκατομμύρια", 200_000_000
    assert_greek "ένα δισεκατομμύριο ένα", 1_000_000_001
    assert_greek "δύο τρισεκατομμύρια", 2_000_000_000_000
  end

  def test_gender
    assert_greek "ένας", 1, gender: :masculine
    assert_greek "μία", 1, gender: :feminine
    assert_greek "τρεις", 3, gender: :feminine
    assert_greek "δεκατρείς", 13, gender: :masculine
    assert_greek "διακόσιοι τέσσερις", 204, gender: :masculine
    assert_greek "χίλιες", 1000, gender: :feminine
    assert_greek "δύο χιλιάδες τριακόσιοι ένας", 2301, gender: :masculine
    assert_greek "ένα εκατομμύριο μία", 1_000_001, gender: :feminine
  end

  def test_decimals
    assert_greek "ένα κόμμα πέντε", 1.5
    assert_greek "τρία κόμμα μηδέν πέντε", 3.05
    assert_greek "μείον μηδέν κόμμα πέντε", -0.5
    assert_greek "μηδέν κόμμα ένα", 0.1
    assert_greek "μηδέν κόμμα μηδέν μηδέν μηδέν μηδέν ένα", 1e-5
    assert_greek "δύο", 2.0
    assert_greek "μηδέν κόμμα είκοσι πέντε", Rational(1, 4)
    assert_greek "χίλια διακόσια τριάντα τέσσερα κόμμα πέντε χιλιάδες εξακόσια εβδομήντα οκτώ", 1234.5678
    assert_greek "δώδεκα κόμμα πέντε", BigDecimal("12.50")
  end

  def test_decimal_gender
    assert_greek "μία κόμμα τρεις", 1.3, gender: :feminine
    assert_greek "ένας κόμμα ένας", 1.1, gender: :masculine
  end

  def test_convert_decimal_keeps_written_digits
    assert_equal "ένα κόμμα πενήντα", Num2Greek.convert_decimal(1, "50")
    assert_equal "δύο κόμμα μηδέν", Num2Greek.convert_decimal(2, "0")
    assert_equal "μείον μηδέν κόμμα μηδέν πέντε", Num2Greek.convert_decimal(0, "05", negative: true)
    assert_equal "μία κόμμα δέκα", Num2Greek.convert_decimal(1, "10", gender: :feminine)
    assert_raises(ArgumentError) { Num2Greek.convert_decimal(-1, "5") }
    assert_raises(ArgumentError) { Num2Greek.convert_decimal(1, 5) }
    assert_raises(ArgumentError) { Num2Greek.convert_decimal(1, "5a") }
    assert_raises(ArgumentError) { Num2Greek.convert_decimal(1, "") }
    assert_raises(RangeError) { Num2Greek.convert_decimal(1, "1234567890123456") }
  end

  def test_invalid_decimals
    assert_raises(ArgumentError) { Num2Greek.convert(Rational(1, 3)) }
    assert_raises(ArgumentError) { Num2Greek.convert(Float::NAN) }
    assert_raises(ArgumentError) { Num2Greek.convert(Float::INFINITY) }
    assert_raises(ArgumentError) { Num2Greek.convert(Complex(1, 2)) }
    assert_raises(RangeError) { Num2Greek.convert(0.1 + 0.2) }
    assert_raises(RangeError) { Num2Greek.convert(1e15) }
  end

  def test_strings_in_c_notation
    assert_greek "ένα κόμμα διακόσια τριάντα τέσσερα", "1.234", notation: :c
    assert_greek "ένα κόμμα πενήντα", "1.50", notation: :c
    assert_greek "μείον μηδέν κόμμα μηδέν πέντε", "-0.05", notation: :c
    assert_greek "χίλια", "1_000", notation: :c
    assert_greek "μία", "+1", notation: :c, gender: :feminine
    %w[1,5 1.000.000 1.000,5 .5 1. 1_ abc].each do |text|
      assert_raises(ArgumentError, text) { Num2Greek.convert(text, notation: :c) }
    end
  end

  def test_strings_in_greek_notation
    assert_greek "χίλια διακόσια τριάντα τέσσερα", "1.234", notation: :greek
    assert_greek "ένα κόμμα πενήντα", "1,50", notation: :greek
    assert_greek "ένα εκατομμύριο κόμμα πέντε", "1.000.000,5", notation: :greek
    %w[1.5 1.0000 1,5,5 1,5.000 1.000_000].each do |text|
      assert_raises(ArgumentError, text) { Num2Greek.convert(text, notation: :greek) }
    end
  end

  def test_notation_does_not_affect_numbers
    assert_greek "ένα κόμμα διακόσια τριάντα τέσσερα", 1.234, notation: :greek
  end

  def test_notation_from_locale
    assert_equal :greek, Num2Greek.notation_from_locale({ "LANG" => "el_GR.UTF-8" })
    assert_equal :greek, Num2Greek.notation_from_locale({ "LC_ALL" => "el_CY.UTF-8", "LANG" => "C" })
    assert_equal :c, Num2Greek.notation_from_locale({ "LC_NUMERIC" => "C", "LANG" => "el_GR.UTF-8" })
    assert_equal :c, Num2Greek.notation_from_locale({ "LANG" => "en_US.UTF-8" })
    assert_equal :c, Num2Greek.notation_from_locale({ "LC_ALL" => "", "LANG" => "C" })
    assert_equal :c, Num2Greek.notation_from_locale({})
  end

  def test_string_uses_locale_by_default
    original = ENV.to_h.slice("LC_ALL", "LC_NUMERIC", "LANG")
    ENV.update("LC_ALL" => nil, "LC_NUMERIC" => nil, "LANG" => "el_GR.UTF-8")

    assert_greek "χίλια", "1.000"
    ENV["LANG"] = "C"

    assert_greek "ένα κόμμα μηδέν μηδέν μηδέν", "1.000"
  ensure
    ENV.update({ "LC_ALL" => nil, "LC_NUMERIC" => nil, "LANG" => nil }.merge(original))
  end

  def test_results_are_never_frozen
    [0, -0, 5, 1000, 1.5, "0", "0.0"].each do |number|
      refute_predicate Num2Greek.convert(number, notation: :c), :frozen?, number.inspect
    end
    refute_predicate Num2Greek.convert_money(0), :frozen?
    refute_predicate Num2Greek.convert_decimal(0, "0"), :frozen?
    assert_equal "μηδέν ευρώ", Num2Greek.convert(0) << " ευρώ"
    assert_equal "μηδέν", Num2Greek.convert(0), "the shared constant must not have changed"
  end

  def with_default_notation(setting)
    Num2Greek.default_notation = setting
    yield
  ensure
    Num2Greek.default_notation = nil
  end

  def test_default_notation_symbol
    with_default_notation(:greek) { assert_greek "χίλια", "1.000" }
    with_default_notation(:c) { assert_greek "ένα κόμμα μηδέν μηδέν μηδέν", "1.000" }
  end

  def test_default_notation_callable_is_checked_on_every_call
    current = :c
    with_default_notation(-> { current }) do
      assert_greek "ένα κόμμα πέντε", "1.5"
      current = :greek

      assert_greek "ένα κόμμα πέντε", "1,5"
    end
  end

  def test_explicit_notation_beats_default_notation
    with_default_notation(:greek) { assert_greek "ένα κόμμα πέντε", "1.5", notation: :c }
  end

  def test_default_notation_nil_uses_environment
    with_default_notation(nil) { assert_equal Num2Greek.notation_from_locale, Num2Greek.default_notation }
  end

  def test_invalid_default_notation
    assert_raises(ArgumentError) { Num2Greek.default_notation = :en }
    with_default_notation(-> { :en }) do
      assert_raises(ArgumentError) { Num2Greek.convert("1") }
    end
  end

  def test_notation_for_locale
    assert_equal :greek, Num2Greek.notation_for_locale(:el)
    assert_equal :greek, Num2Greek.notation_for_locale("el-GR")
    assert_equal :c, Num2Greek.notation_for_locale(:en)
    assert_equal :c, Num2Greek.notation_for_locale(nil)
  end

  def test_unknown_notation
    assert_raises(ArgumentError) { Num2Greek.convert("1", notation: :en) }
  end

  def test_money_strings
    assert_equal "δύο ευρώ και πενήντα λεπτά", Num2Greek.convert_money("2.5", notation: :c)
    assert_equal "χίλια διακόσια ευρώ και πέντε λεπτά", Num2Greek.convert_money("1.200,05", notation: :greek)
    assert_equal "μείον ένα λεπτό", Num2Greek.convert_money("-0.01", notation: :c)
    assert_raises(ArgumentError) { Num2Greek.convert_money("1.005", notation: :c) }
  end

  def test_money
    assert_equal "ένα ευρώ", Num2Greek.convert_money(1)
    assert_equal "δύο ευρώ και πενήντα λεπτά", Num2Greek.convert_money(2.5)
    assert_equal "δύο ευρώ και πέντε λεπτά", Num2Greek.convert_money(2.05)
    assert_equal "τρία ευρώ", Num2Greek.convert_money(3.0)
    assert_equal "ένα ευρώ και ένα λεπτό", Num2Greek.convert_money(1.01)
    assert_equal "ενενήντα εννέα λεπτά", Num2Greek.convert_money(0.99)
    assert_equal "μηδέν ευρώ", Num2Greek.convert_money(0)
    assert_equal "είκοσι ένα ευρώ και είκοσι ένα λεπτά", Num2Greek.convert_money(21.21)
    assert_equal "δύο χιλιάδες τριακόσια ευρώ", Num2Greek.convert_money(2300)
    assert_equal "ένα εκατομμύριο ευρώ", Num2Greek.convert_money(1_000_000)
    assert_equal "μείον πενήντα λεπτά", Num2Greek.convert_money(-0.5)
    assert_equal "δώδεκα ευρώ και πενήντα λεπτά", Num2Greek.convert_money(BigDecimal("12.50"))
    assert_equal "εβδομήντα πέντε λεπτά", Num2Greek.convert_money(Rational(3, 4))
  end

  def test_invalid_money
    assert_raises(ArgumentError) { Num2Greek.convert_money(1.005) }
    assert_raises(ArgumentError) { Num2Greek.convert_money(0.1 + 0.2) }
    assert_raises(ArgumentError) { Num2Greek.convert_money(Rational(1, 3)) }
    assert_raises(ArgumentError) { Num2Greek.convert_money(:one) }
    assert_raises(RangeError) { Num2Greek.convert_money(10**15) }
  end

  def test_negative
    assert_greek "μείον πέντε", -5
  end

  def test_invalid_input
    assert_raises(ArgumentError) { Num2Greek.convert(:one) }
    assert_raises(ArgumentError) { Num2Greek.convert(1, gender: :plural) }
    assert_raises(RangeError) { Num2Greek.convert(10**15) }
    assert_equal [
      "εννιακόσια ενενήντα εννέα τρισεκατομμύρια",
      "εννιακόσια ενενήντα εννέα δισεκατομμύρια",
      "εννιακόσια ενενήντα εννέα εκατομμύρια",
      "εννιακόσιες ενενήντα εννέα χιλιάδες",
      "εννιακόσια ενενήντα εννέα"
    ].join(" "), Num2Greek.convert(Num2Greek::MAX)
  end
end
