# frozen_string_literal: true

require_relative "../num2greek"

module Num2Greek
  # View helpers, in the style of Rails' number_to_* helpers. The Railtie adds
  # them to every Rails view; elsewhere, include the module yourself.
  #
  #   <%= number_to_greek_words(invoice.quantity, gender: :feminine) %>
  #   <%= number_to_greek_money(invoice.total) %>
  #
  # nil and blank strings (an empty form field) give nil. Invalid input
  # raises, as the library does.
  module Helper
    # Num2Greek.convert, taking the same options.
    def number_to_greek_words(number, **options)
      Num2Greek.convert(number, **options) unless Helper.blank?(number)
    end

    # Num2Greek.convert_money, taking the same options.
    def number_to_greek_money(amount, **options)
      Num2Greek.convert_money(amount, **options) unless Helper.blank?(amount)
    end

    def self.blank?(value)
      value.nil? || (value.is_a?(String) && value.strip.empty?)
    end
  end
end
