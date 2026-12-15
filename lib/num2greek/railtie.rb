# frozen_string_literal: true

require "rails/railtie"

module Num2Greek
  # Loaded automatically when the gem is required inside a Rails app.
  #
  # - Text without notation: follows I18n.locale, the language of the current
  #   request, instead of the server's environment: :greek for Greek locales
  #   (:el, :"el-GR", ...), :c for any other. To use the environment instead,
  #   set Num2Greek.default_notation = nil in an initializer; to fix one
  #   notation, set it to :c or :greek.
  # - Adds number_to_greek_words and number_to_greek_money to all views.
  class Railtie < Rails::Railtie
    initializer "num2greek.default_notation" do
      Num2Greek.default_notation = -> { Num2Greek.notation_for_locale(I18n.locale) }
    end

    initializer "num2greek.helper" do
      # Loaded here, not at the top: this file is required while num2greek.rb
      # is still loading, and helper.rb requires num2greek.rb (a circular require).
      ActiveSupport.on_load(:action_view) do
        require_relative "helper"
        include Num2Greek::Helper
      end
    end
  end
end
