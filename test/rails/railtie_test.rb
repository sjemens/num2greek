# frozen_string_literal: true

# Runs in its own process (rake test:rails): booting Rails changes
# Num2Greek.default_notation for the whole process.

$LOAD_PATH.unshift File.expand_path("../../lib", __dir__)

require "rails"
require "action_controller/railtie"
require "num2greek" # after Rails, as Bundler.require does it
require "minitest/autorun"

class RailtieTestApp < Rails::Application
  config.eager_load = false
  config.logger = Logger.new(nil)
  config.secret_key_base = "test"
  config.i18n.available_locales = %i[en el]
  config.i18n.default_locale = :en
end
RailtieTestApp.initialize!

class RailtieTest < Minitest::Test
  def test_railtie_is_loaded
    assert defined?(Num2Greek::Railtie)
  end

  def test_text_follows_i18n_locale_not_environment
    ENV["LANG"] = "el_GR.UTF-8"

    assert_equal "ένα κόμμα διακόσια τριάντα τέσσερα", I18n.with_locale(:en) { Num2Greek.convert("1.234") }

    ENV["LANG"] = "C"

    assert_equal "χίλια διακόσια τριάντα τέσσερα", I18n.with_locale(:el) { Num2Greek.convert("1.234") }
    assert_equal "ένα κόμμα πέντε", I18n.with_locale(:el) { Num2Greek.convert("1,5") }
    assert_equal "δύο ευρώ και πενήντα λεπτά", I18n.with_locale(:el) { Num2Greek.convert_money("2,50") }
  end

  def test_locale_is_per_thread
    results = %i[el en].map do |locale|
      Thread.new { I18n.with_locale(locale) { Num2Greek.convert("1.000") } }
    end.map(&:value)

    assert_equal ["χίλια", "ένα κόμμα μηδέν μηδέν μηδέν"], results
  end

  def test_explicit_notation_wins
    assert_equal "ένα κόμμα πέντε", I18n.with_locale(:el) { Num2Greek.convert("1.5", notation: :c) }
  end

  def test_view_helpers
    html = I18n.with_locale(:el) do
      ActionController::Base.render(
        inline: "<p><%= number_to_greek_words('1.234') %> | <%= number_to_greek_money(BigDecimal('2.5')) %> " \
                "| <%= number_to_greek_words(nil).inspect %></p>"
      )
    end

    assert_equal "<p>χίλια διακόσια τριάντα τέσσερα | δύο ευρώ και πενήντα λεπτά | nil</p>", html
  end
end
