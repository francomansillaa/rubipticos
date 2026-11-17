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
    assert_includes text, I18n.t("games.share.cta", url: "https://rubipticos.example.com")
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

  test "includes cta line with url when url is provided" do
    game = games(:ana_facil)

    text = ShareTextBuilder.call(game: game, url: "https://rubipticos.example.com/jugar")

    assert_includes text, I18n.t("games.share.cta", url: "https://rubipticos.example.com/jugar")
    assert_equal 4, text.lines.size
  end

  test "omits url line when url is not provided" do
    game = games(:ana_facil)

    text = ShareTextBuilder.call(game: game)

    assert_not_includes text, "http"
    assert_equal 3, text.lines.size
  end

  test "formats singular attempt count" do
    game = games(:ana_facil)
    game.attempts.delete_all
    game.attempts.create!(guess: "PRUEBA")

    text = ShareTextBuilder.call(game: game)

    assert_includes text, I18n.t("games.share.attempts", count: 1)
  end

  test "formats plural attempts count" do
    game = games(:ana_facil)
    game.attempts.delete_all
    game.attempts.create!(guess: "UNO")
    game.attempts.create!(guess: "DOS")

    text = ShareTextBuilder.call(game: game)

    assert_includes text, I18n.t("games.share.attempts", count: 2)
  end
end
