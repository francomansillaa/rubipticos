require "test_helper"

class RemainingScreensTest < ActionDispatch::IntegrationTest
  setup do
    post player_path, params: { player: { name: "Jugadora Restantes" } }
    @player = Player.find_by!(name: "Jugadora Restantes")
  end

  test "the streak screen shows the title, the lead and both counters" do
    get streak_url

    assert_response :success
    assert_select "h1.page-title", text: "Mi racha"
    assert_select "p.page-lead", text: "Seguimiento diario de Jugadora Restantes"
    assert_select ".streak-counters .streak-counter", 2
    assert_select ".streak-counter h2.streak-counter-label", text: "Racha actual"
    assert_select ".streak-counter h2.streak-counter-label", text: "Mejor racha"
    assert_select ".streak-counter p.streak-counter-value-current", text: "0 días"
    assert_select ".streak-counter p.streak-counter-value-best", text: "0 días"
  end

  test "the streak screen without a streak shows the indigo chip and its message" do
    get streak_url

    assert_response :success
    assert_select ".streak-status" do
      assert_select "span.player-chip.player-chip-indigo", text: "Sin racha"
      assert_select "h2.streak-status-title", text: I18n.t("streaks.show.empty.heading")
      assert_select "p.streak-status-text", text: I18n.t("streaks.show.empty.body")
    end
  end

  test "a broken streak with a record shows the amber chip and the best streak" do
    @player.update!(current_streak: 3, best_streak: 5, last_played_on: Date.current - 3.days)

    get streak_url

    assert_response :success
    assert_select ".streak-status" do
      assert_select "span.player-chip.player-chip-amber", text: "Racha cortada"
      assert_select "h2.streak-status-title", text: I18n.t("streaks.show.broken_with_record.heading")
      assert_select "p.streak-status-text", text: /5 días/
    end
  end

  test "an active streak shows the success chip and the last played date" do
    @player.update!(current_streak: 2, best_streak: 4, last_played_on: Date.current)

    get streak_url

    assert_response :success
    assert_select ".streak-status" do
      assert_select "span.player-chip.player-chip-success", text: "Racha activa"
      assert_select "p.streak-status-lead", text: I18n.t("streaks.show.active_notice")
      assert_select "p.streak-status-note", text: /Último críptico resuelto/
    end
  end

  test "the streak screen offers the primary play button and drops the bootstrap cards" do
    get streak_url

    assert_response :success
    assert_select ".streak-cta a.btn.btn-primary.streak-play[href=?]", root_path, text: "Ir a jugar"
    assert_select ".card", count: 0
    assert_select ".alert", count: 0
  end

  test "the how to play screen shows the anatomy panel with the example block" do
    get how_to_play_path

    assert_response :success
    assert_select "h1.page-title", text: "Cómo se juega"
    assert_select "p.page-lead", text: I18n.t("how_to_play.show.subtitle")
    assert_select "section.how-to-play-panel" do
      assert_select "h2.how-to-play-panel-title", text: I18n.t("how_to_play.show.anatomy.heading")
      assert_select ".how-to-play-example span.player-chip.player-chip-indigo", text: "Ejemplo"
      assert_select ".how-to-play-example p.how-to-play-example-statement", text: I18n.t("how_to_play.show.anatomy.example_statement")
      assert_select ".how-to-play-example p.how-to-play-example-breakdown", text: I18n.t("how_to_play.show.anatomy.example_breakdown")
    end
  end

  test "the how to play screen shows one type card per cryptic type with its example and answer" do
    get how_to_play_path

    assert_response :success
    assert_select ".how-to-play-types article.how-to-play-type", Cryptic::CRYPTIC_TYPES.size
    assert_select ".how-to-play-type h3.how-to-play-type-name", text: "Anagrama"
    assert_select ".how-to-play-type dl.how-to-play-type-detail dd.how-to-play-type-example",
                  text: I18n.t("how_to_play.show.types.items.anagrama.example")
    assert_select ".how-to-play-type dl.how-to-play-type-detail dd.how-to-play-type-answer", text: "ROMA"
    assert_select ".how-to-play-type-term", text: "Ejemplo:"
    assert_select ".how-to-play-type-term", text: "Respuesta:"
  end

  test "the how to play screen shows the hints, scoring and streak rules as lists" do
    get how_to_play_path

    assert_response :success
    assert_select ".how-to-play-rules section.how-to-play-rule", 3
    assert_select ".how-to-play-rule h2.how-to-play-rule-title", text: I18n.t("how_to_play.show.hints.heading")
    assert_select ".how-to-play-rule h2.how-to-play-rule-title", text: I18n.t("how_to_play.show.scoring.heading")
    assert_select ".how-to-play-rule h2.how-to-play-rule-title", text: I18n.t("how_to_play.show.streaks.heading")
    assert_select ".how-to-play-rule ul.how-to-play-rule-list li.how-to-play-rule-item", 10
    assert_select "li.how-to-play-rule-item", text: I18n.t("how_to_play.show.hints.items.surrender")
    assert_select "li.how-to-play-rule-item", text: I18n.t("how_to_play.show.scoring.items.minimum")
    assert_select "li.how-to-play-rule-item", text: I18n.t("how_to_play.show.streaks.items.reset")
  end

  test "the how to play screen closes with the play call and drops the bootstrap cards" do
    get how_to_play_path

    assert_response :success
    assert_select ".how-to-play-cta p.how-to-play-cta-text", text: I18n.t("how_to_play.show.cta")
    assert_select ".how-to-play-cta a.btn.btn-primary.how-to-play-play[href=?]", root_path, text: "Ir a jugar"
    assert_select ".card", count: 0
    assert_select ".alert", count: 0
  end

  test "the reset screen keeps the warning visible with its label and role" do
    get new_player_reset_path

    assert_response :success
    assert_select ".player-form-card h1.player-form-title", text: "Empezar como otro jugador"
    assert_select ".player-form-card .reset-warning[role='alert']" do
      assert_select "span.reset-warning-label", text: /Atención/
      assert_select "i.reset-warning-icon[aria-hidden='true']"
      assert_select "p.reset-warning-text", text: I18n.t("players.resets.new.warning")
    end
    assert_select ".alert-warning", count: 0
  end

  test "the reset screen offers the danger confirmation and the secondary cancel action" do
    get new_player_reset_path

    assert_response :success
    assert_select ".reset-actions" do
      assert_select "form.reset-action-form[action=?][method='post']", player_reset_path do
        assert_select "button.btn.btn-danger.reset-action", text: "Confirmar"
      end
      assert_select "a.btn.btn-secondary.reset-action[href=?]", root_path, text: "Cancelar"
    end
    assert_select ".btn-outline-secondary", count: 0
  end

  test "a flash message is rendered with the theme classes and a dismiss button" do
    patch player_path, params: { player: { name: "Jugadora Renombrada" } }
    follow_redirect!

    assert_response :success
    assert_select ".flash-stack .alert.alert-success.alert-dismissible.flash-item[role='alert']",
                  text: /Cambiaste tu nombre correctamente/ do
      assert_select "button.btn-close.flash-close[data-bs-dismiss='alert'][aria-label='Cerrar']"
    end
  end
end
