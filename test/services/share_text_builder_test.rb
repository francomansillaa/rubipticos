require "test_helper"

class ShareTextBuilderTest < ActiveSupport::TestCase
  test "builds share text for solved game without revealing answer or explanation" do
    game = games(:ana_facil)
    game.update!(
      points: 85,
      hints_used: 1,
      started_at: Time.zone.parse("2026-05-01 10:00:00"),
      finished_at: Time.zone.parse("2026-05-01 10:02:35")
    )

    text = ShareTextBuilder.call(game: game, url: "https://rubipticos.example.com")

    expected_header = "#{I18n.t("app.name")} ##{game.cryptic.source_id} (#{I18n.t("cryptics.difficulties.#{game.cryptic.difficulty}")})"
    assert_includes text, expected_header
    assert_includes text, "Resuelto - 85 pts"
    assert_includes text, "1 pista"
    assert_includes text, "Tiempo: 02:35"
    assert_includes text, "https://rubipticos.example.com"
    assert_not_includes text, game.cryptic.answer
    assert_not_includes text, game.cryptic.explanation
  end

  test "builds share text for surrendered game without revealing answer or explanation" do
    game = games(:bruno_medio)
    game.update!(
      status: :surrendered,
      points: 0,
      hints_used: 0,
      started_at: Time.zone.parse("2026-05-01 10:00:00"),
      finished_at: Time.zone.parse("2026-05-01 10:01:05")
    )

    text = ShareTextBuilder.call(game: game)

    expected_header = "#{I18n.t("app.name")} ##{game.cryptic.source_id} (#{I18n.t("cryptics.difficulties.#{game.cryptic.difficulty}")})"
    assert_includes text, expected_header
    assert_includes text, "Sin resolver - 0 pts"
    assert_includes text, "sin pistas"
    assert_includes text, "Tiempo: 01:05"
    assert_not_includes text, game.cryptic.answer
    assert_not_includes text, game.cryptic.explanation
  end
end
