# frozen_string_literal: true

require_relative "test_helper"
require "num2greek/helper"

class HelperTest < Minitest::Test
  include Num2Greek::Helper

  def test_number_to_greek_words
    assert_equal "τρεις", number_to_greek_words(3, gender: :feminine)
    assert_equal "ένα κόμμα πέντε", number_to_greek_words("1.5", notation: :c)
  end

  def test_number_to_greek_money
    assert_equal "δύο ευρώ και πενήντα λεπτά", number_to_greek_money(2.5)
    assert_equal "δύο ευρώ και πενήντα λεπτά", number_to_greek_money("2,5", notation: :greek)
  end

  def test_nil_and_blank_give_nil
    [nil, "", "  "].each do |value|
      assert_nil number_to_greek_words(value)
      assert_nil number_to_greek_money(value)
    end
  end

  def test_invalid_input_raises
    assert_raises(ArgumentError) { number_to_greek_words("abc", notation: :c) }
    assert_raises(ArgumentError) { number_to_greek_money(1.005) }
  end
end
