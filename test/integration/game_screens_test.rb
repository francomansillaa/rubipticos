require "test_helper"

class GameScreensTest < ActionDispatch::IntegrationTest
  setup do
    post player_path, params: { player: { name: "Jugadora Partida" } }
    post games_path, params: { difficulty: "facil" }
    @game = Game.last
  end

  test "the pending screen shows the difficulty chip and the navy panel with the play button" do
    get game_path(@game)

    assert_response :success
    assert_select ".game-main .player-chip.player-chip-indigo", text: "Dificultad: Fácil"
    assert_select ".game-main h1.game-title", text: "Partida en curso"
    assert_select ".game-main .game-start" do
      assert_select "p.game-start-text", text: /el cronómetro/
      assert_select "form[action=?] button.game-start-button", game_start_path(@game), text: "Jugar"
    end
  end

  test "the in-progress screen shows the two columns with the difficulty chip and the statement" do
    post game_start_path(@game)

    get game_path(@game)

    assert_response :success
    assert_select ".game-columns .game-main", 1
    assert_select ".game-columns .game-aside", 1
    assert_select ".game-main .game-chips .player-chip.player-chip-indigo", text: "Dificultad: Fácil"
    assert_select ".game-main h1.game-statement", text: "#{@game.cryptic.statement} #{@game.cryptic.enumeration}"
    assert_select ".game-main h1.game-statement span.game-enumeration", text: @game.cryptic.enumeration
    assert_select ".game-main .game-answer label.game-answer-label", text: "Tu respuesta"
    assert_select ".game-main .game-answer input.game-answer-input[name='attempt[guess]'][pattern='[^0-9]*']"
    assert_select ".game-main .game-answer input[type='submit'][value='Probar respuesta']"
    assert_select ".game-main .game-note", text: ApplicationController.helpers.scoring_note
  end

  test "the hint chip and the hint request button follow the requested hints" do
    post game_start_path(@game)

    get game_path(@game)
    assert_select "turbo-frame##{ActionView::RecordIdentifier.dom_id(@game, :hints)}" do
      assert_select ".game-chips .player-chip.player-chip-indigo", text: "Dificultad: Fácil"
      assert_select ".game-chips .player-chip-amber", count: 0
      assert_select "form[action=?] button.game-hint-button", game_hints_path(@game), text: "Siguiente pista: Tipo"
    end

    post game_hints_path(@game)
    get game_path(@game)

    assert_select ".game-chips .player-chip.player-chip-amber", text: "Pista 1 de 4 · Tipo"
    assert_select ".hint-list .hint-list-item", 1
    assert_select "form[action=?] button.game-hint-button", game_hints_path(@game), text: "Siguiente pista: Definición"
  end

  test "the previous attempts are listed with their counter and the incorrect chip" do
    post game_start_path(@game)

    get game_path(@game)
    assert_select ".game-attempts", count: 0

    2.times { post game_attempts_path(@game), params: { attempt: { guess: "nosoylarespuesta" } } }
    get game_path(@game)

    assert_select ".game-main .game-attempts" do
      assert_select "h2.game-attempts-title .game-attempts-counter", text: "2 de 5"
      assert_select "ul.game-attempt-list li.game-attempt", 2
      assert_select "li.game-attempt .game-attempt-guess", text: "nosoylarespuesta"
      assert_select "li.game-attempt .player-chip.player-chip-danger", text: "Incorrecta"
    end
  end

  test "a lowercase attempt is stored and listed as typed because the uppercase comes from css" do
    post game_start_path(@game)
    post game_attempts_path(@game), params: { attempt: { guess: "intento en minúsculas" } }

    get game_path(@game)

    assert_equal "intento en minúsculas", @game.attempts.last.guess
    assert_select "li.game-attempt span.game-attempt-guess", text: "intento en minúsculas"
  end

  test "the game card shows the stopwatch, the attempts and the current streak" do
    post game_start_path(@game)
    post game_attempts_path(@game), params: { attempt: { guess: "nosoylarespuesta" } }

    get game_path(@game)

    assert_select ".game-aside .game-card" do
      assert_select "h2.game-card-title", text: "Tu partida"
      assert_select "dl.game-stats dt.game-stat-label", text: "Tiempo"
      assert_select "dl.game-stats dd.game-stat-value p[data-controller='stopwatch']"
      assert_select "dl.game-stats dt.game-stat-label", text: "Intentos"
      assert_select "dl.game-stats dd.game-stat-value", text: "1 de 5"
      assert_select "dl.game-stats dt.game-stat-label", text: "Racha actual"
      assert_select "dl.game-stats dd.game-stat-value", text: "0 días"
      assert_select "p.game-card-note", text: ApplicationController.helpers.time_factor_note
    end
  end

  test "the in-progress aside opens the assistant with the chatbot attributes" do
    post game_start_path(@game)

    get game_path(@game)

    assert_select ".game-aside .game-panel" do
      assert_select "h2.game-panel-title", text: "¿Primera vez con un críptico?"
      assert_select "button[type='button'][data-chatbot-target='button'][data-action='chatbot#toggle'][aria-expanded='false'][aria-controls='chatbot-panel']",
                    text: "Abrir el asistente"
    end
  end

  test "the solved result shows the state chip, the answer, the explanation and the points aside" do
    post game_start_path(@game)
    post game_attempts_path(@game), params: { attempt: { guess: @game.cryptic.answer } }

    get game_path(@game)

    assert_response :success
    assert_select ".game-main .game-result-heading" do
      assert_select ".player-chip.player-chip-success", text: "¡Resolviste el críptico!"
      assert_select "h1.game-result-answer", text: @game.cryptic.answer
    end
    assert_select ".game-main p.game-result-statement", text: "#{@game.cryptic.statement} #{@game.cryptic.enumeration}"
    assert_select ".game-main p.game-result-statement span.game-enumeration", text: @game.cryptic.enumeration
    assert_select ".game-main .game-result-meta .game-enumeration", count: 0
    assert_select ".game-main .game-explanation p.game-explanation-text", text: @game.cryptic.explanation
    assert_select ".game-main .game-actions a[href=?]", root_path, text: "Jugar otro críptico"
    assert_select ".game-main .game-actions a[href=?]", leaderboards_path, text: "Ver la tabla"
    assert_select ".game-aside .game-panel.game-points" do
      assert_select "p.game-points-label", text: "Puntos de esta partida"
      assert_select "p.game-points-value", text: @game.reload.points.to_s
    end
  end

  test "the surrendered result shows the state chip and no points" do
    post game_start_path(@game)
    post game_surrender_path(@game)

    get game_path(@game)

    assert_response :success
    assert_select ".game-main .game-result-heading .player-chip.player-chip-danger", text: "Partida terminada sin resolver"
    assert_select ".game-aside .game-points p.game-points-value", text: "0"
    assert_select ".game-main .game-answer", count: 0
    assert_select ".game-main .game-attempts", count: 0
  end
end
