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
  # +gender+ (:neuter, :masculine or :feminine) sets the agreement of the
  # inflecting words that are not bound to a scale noun: the final group
  # below 1000 and a bare χίλια/χίλιοι/χίλιες.
  def convert(number, gender: :neuter)
    raise ArgumentError, "expected an Integer, got #{number.class}" unless number.is_a?(Integer)
    raise ArgumentError, "unknown gender #{gender.inspect}" unless GENDERS.include?(gender)
    raise RangeError, "#{number} is out of range (|n| <= #{MAX})" if number.abs > MAX

    return SMALL[0] if number.zero?
    return "μείον #{convert(-number, gender: gender)}" if number.negative?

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

  private_class_method :below_thousand, :small
end
