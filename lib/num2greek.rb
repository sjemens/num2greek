# frozen_string_literal: true

require_relative "num2greek/version"

# Converts integers to Modern Greek number words.
#
#   Num2Greek.convert(1984)                    # => "χίλια εννιακόσια ογδόντα τέσσερα"
#   Num2Greek.convert(3, gender: :feminine)    # => "τρεις"
module Num2Greek
  GENDERS = %i[neuter masculine feminine].freeze
  MAX = (10**15) - 1

  # Neuter forms, which are also the forms used for plain counting.
  SMALL = %w[
    μηδέν ένα δύο τρία τέσσερα πέντε έξι επτά οκτώ εννέα
    δέκα έντεκα δώδεκα δεκατρία δεκατέσσερα δεκαπέντε δεκαέξι δεκαεπτά δεκαοκτώ δεκαεννέα
  ].freeze

  # Only 1, 3, 4, 13 and 14 inflect for gender below 20.
  GENDER_FORMS = {
    neuter: {},
    masculine: { 1 => "ένας", 3 => "τρεις", 4 => "τέσσερις", 13 => "δεκατρείς", 14 => "δεκατέσσερις" },
    feminine: { 1 => "μία", 3 => "τρεις", 4 => "τέσσερις", 13 => "δεκατρείς", 14 => "δεκατέσσερις" }
  }.freeze

  TENS = [nil, nil, "είκοσι", "τριάντα", "σαράντα", "πενήντα", "εξήντα", "εβδομήντα", "ογδόντα", "ενενήντα"].freeze

  # Stems for 200–900 and 1000 (χίλι-); the ending carries the gender.
  HUNDRED_STEMS = [nil, nil, "διακόσι", "τριακόσι", "τετρακόσι", "πεντακόσι",
                   "εξακόσι", "επτακόσι", "οκτακόσι", "εννιακόσι"].freeze
  ENDINGS = { neuter: "α", masculine: "οι", feminine: "ες" }.freeze

  # Scales above a thousand are neuter nouns, so their multipliers are neuter.
  SCALES = [
    [10**12, "τρισεκατομμύριο", "τρισεκατομμύρια"],
    [10**9, "δισεκατομμύριο", "δισεκατομμύρια"],
    [10**6, "εκατομμύριο", "εκατομμύρια"]
  ].freeze

  module_function

  # Returns the Greek words for +number+.
  #
  # +number+ is an Integer or any real number with a finite decimal
  # expansion: a Float, a Rational such as 1/4, or a BigDecimal. Decimals are
  # read as "<integer part> κόμμα <fractional digits>", with each leading zero
  # of the fraction read as μηδέν: 3.05 => "τρία κόμμα μηδέν πέντε".
  # Floats are read as they print, so 0.1 is "μηδέν κόμμα ένα".
  #
  # +gender+ (:neuter, :masculine or :feminine) sets the agreement of the
  # inflecting words that are not bound to a scale noun: the final group
  # below 1000 and a bare χίλια/χίλιοι/χίλιες, in both the integer part and
  # the fraction.
  def convert(number, gender: :neuter)
    raise ArgumentError, "unknown gender #{gender.inspect}" unless GENDERS.include?(gender)

    number.is_a?(Integer) ? integer_words(number, gender) : decimal_words(exact(number), gender)
  end

  # Reads an amount of money in euros, always with two-digit cents:
  #
  #   Num2Greek.convert_money(1)     # => "ένα ευρώ"
  #   Num2Greek.convert_money(2.5)   # => "δύο ευρώ και πενήντα λεπτά"
  #   Num2Greek.convert_money(0.01)  # => "ένα λεπτό"
  #
  # Zero euros are left out when there are cents, and zero cents are left out
  # entirely. Both nouns are neuter, so the words are always neuter.
  # Amounts with fractions of a cent raise ArgumentError rather than being
  # rounded.
  def convert_money(amount)
    cents = exact(amount) * 100
    raise ArgumentError, "#{amount} has fractions of a cent" unless cents.denominator == 1

    euros, cents = cents.to_i.abs.divmod(100)
    parts = []
    parts << "#{integer_words(euros, :neuter)} ευρώ" if euros.positive? || cents.zero?
    parts << "#{integer_words(cents, :neuter)} #{cents == 1 ? "λεπτό" : "λεπτά"}" if cents.positive?

    words = parts.join(" και ")
    amount.negative? ? "μείον #{words}" : words
  end

  # Reads a decimal from its written parts, keeping every fractional digit,
  # trailing zeros included:
  #
  #   Num2Greek.convert_decimal(1, "50")                  # => "ένα κόμμα πενήντα"
  #   Num2Greek.convert_decimal(0, "05", negative: true)  # => "μείον μηδέν κόμμα μηδέν πέντε"
  #
  # +whole+ is the non-negative integer part and +fraction_digits+ the digits
  # after the decimal mark, as a String. Use this when the input is text;
  # #convert only sees a number's value, so it reads 1.50 as 1.5.
  def convert_decimal(whole, fraction_digits, negative: false, gender: :neuter)
    raise ArgumentError, "unknown gender #{gender.inspect}" unless GENDERS.include?(gender)
    unless whole.is_a?(Integer) && !whole.negative?
      raise ArgumentError, "whole part must be a non-negative Integer, got #{whole.inspect}"
    end
    unless fraction_digits.is_a?(String) && fraction_digits.match?(/\A\d+\z/)
      raise ArgumentError, "fraction digits must be a String of digits, got #{fraction_digits.inspect}"
    end

    fraction = fraction_digits.to_i
    if fraction > MAX
      raise RangeError, "#{whole}.#{fraction_digits} has too many decimal digits (at most #{MAX.digits.size})"
    end

    leading_zeros = fraction_digits.size - fraction.digits.size
    words = [integer_words(whole, gender), "κόμμα", *([SMALL[0]] * leading_zeros), integer_words(fraction, gender)]
    words.unshift("μείον") if negative
    words.join(" ")
  end

  # Converts any real number to an exact Rational.
  def exact(number)
    case number
    when Integer
      Rational(number)
    when Float
      raise ArgumentError, "#{number} is not a finite number" unless number.finite?

      # Float#to_s gives the shortest decimal that round-trips, not the binary value.
      Rational(number.to_s)
    when Numeric
      raise ArgumentError, "#{number} is not a real number" unless number.real?

      number.to_r
    else
      raise ArgumentError, "expected a number, got #{number.class}"
    end
  end

  def decimal_words(number, gender)
    return integer_words(number.to_i, gender) if number.denominator == 1

    places = decimal_places(number)
    whole = number.abs.truncate
    fraction = ((number.abs - whole) * (10**places)).to_i
    convert_decimal(whole, fraction.to_s.rjust(places, "0"), negative: number.negative?, gender: gender)
  end

  # Number of decimal places in the expansion of +number+, which is finite
  # only when its denominator has no prime factors other than 2 and 5.
  def decimal_places(number)
    denominator = number.denominator
    counts = [2, 5].map do |prime|
      count = 0
      while (denominator % prime).zero?
        denominator /= prime
        count += 1
      end
      count
    end
    raise ArgumentError, "#{number} has no finite decimal expansion" unless denominator == 1

    counts.max
  end

  def integer_words(number, gender)
    raise RangeError, "#{number} is out of range (|n| <= #{MAX})" if number.abs > MAX

    return SMALL[0] if number.zero?
    return "μείον #{integer_words(-number, gender)}" if number.negative?

    parts = []
    rest = number

    SCALES.each do |value, singular, plural|
      count, rest = rest.divmod(value)
      next if count.zero?

      parts << "#{below_thousand(count, :neuter)} #{count == 1 ? singular : plural}"
    end

    thousands, rest = rest.divmod(1000)
    if thousands == 1
      parts << "χίλι#{ENDINGS[gender]}"
    elsif thousands > 1
      # χιλιάδες is feminine, so its multiplier is too.
      parts << "#{below_thousand(thousands, :feminine)} χιλιάδες"
    end

    parts << below_thousand(rest, gender) if rest.positive?
    parts.join(" ")
  end

  # Words for 1..999 in the given gender.
  def below_thousand(number, gender)
    hundreds, rest = number.divmod(100)
    parts = []

    if hundreds == 1
      parts << (rest.zero? ? "εκατό" : "εκατόν")
    elsif hundreds > 1
      parts << "#{HUNDRED_STEMS[hundreds]}#{ENDINGS[gender]}"
    end

    if rest >= 20
      tens, units = rest.divmod(10)
      parts << TENS[tens]
      parts << small(units, gender) if units.positive?
    elsif rest.positive?
      parts << small(rest, gender)
    end

    parts.join(" ")
  end

  def small(number, gender)
    GENDER_FORMS[gender].fetch(number) { SMALL[number] }
  end

  private_class_method :exact, :integer_words, :decimal_words, :decimal_places, :below_thousand, :small
end
