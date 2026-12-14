# frozen_string_literal: true

require_relative "test_helper"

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

  def test_negative
    assert_greek "μείον πέντε", -5
  end

  def test_invalid_input
    assert_raises(ArgumentError) { Num2Greek.convert(1.5) }
    assert_raises(ArgumentError) { Num2Greek.convert(1, gender: :plural) }
    assert_raises(RangeError) { Num2Greek.convert(10**15) }
    assert_equal "εννιακόσια ενενήντα εννέα τρισεκατομμύρια εννιακόσια ενενήντα εννέα δισεκατομμύρια εννιακόσια ενενήντα εννέα εκατομμύρια εννιακόσιες ενενήντα εννέα χιλιάδες εννιακόσια ενενήντα εννέα",
                 Num2Greek.convert(Num2Greek::MAX)
  end
end
