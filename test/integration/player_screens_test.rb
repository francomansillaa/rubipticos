require "test_helper"

class PlayerScreensTest < ActionDispatch::IntegrationTest
  include CrypticBuilderTestHelper

  setup do
    post player_path, params: { player: { name: "Jugadora Pantallas" } }
  end

  test "the home hero greets the player and links to the play options" do
    get root_url

    assert_response :success
    assert_select ".player-panel .player-panel-eyebrow", text: "¡Hola, Jugadora Pantallas!"
    assert_select ".player-panel h1.player-panel-title", text: "Bienvenido a Rubípticos"
    assert_select ".player-panel a[href='#play-options']", text: "Jugar ahora"
    assert_select "section#play-options"
  end

  test "the home hero opens the assistant with the chatbot attributes" do
    get root_url

    assert_response :success
    assert_select ".player-panel button[type='button'][data-chatbot-target='button'][data-action='chatbot#toggle'][aria-expanded='false'][aria-controls='chatbot-panel']",
                  text: "Cómo se juega"
  end

  test "the play options show the difficulty card and the leaderboard card" do
    get root_url

    assert_response :success
    assert_select "#play-options .player-card", 2
    assert_select "#play-options .player-chip.player-chip-indigo", text: "Partida libre"
    assert_select "#play-options .player-chip.player-chip-success", text: "Competencia"
    assert_select "#play-options a[href=?]", leaderboards_path, text: "Ver la tabla completa"
  end

  test "the daily cryptic card is shown with its chip when there is a cryptic for today" do
    create_cryptic!(source_id: "daily-screens-1", answer: "MATE", daily_eligible: true)

    get root_url

    assert_response :success
    assert_select "#play-options .player-card", 3
    assert_select "#play-options .player-chip.player-chip-amber", text: "Vale el doble"
    assert_select "#play-options form[action=?]", daily_game_path
  end

  test "the difficulty options are keyboard accessible radios inside their labels" do
    get root_url

    assert_response :success
    assert_select "#play-options form[action=?][method='post']", games_path do
      assert_select "fieldset legend.visually-hidden", text: "Dificultad"
      assert_select "label.player-option", Cryptic::DIFFICULTIES.size
      assert_select "label.player-option input[type='radio'][name='difficulty']", Cryptic::DIFFICULTIES.size

      Cryptic::DIFFICULTIES.each do |difficulty|
        assert_select "label.player-option input[type='radio'][value=?]", difficulty
      end

      assert_select "input[type='radio'][name='difficulty'][checked='checked'][value=?]", Cryptic::DIFFICULTIES.first
      assert_select "input[type='radio'][name='difficulty'].visually-hidden", count: 0
      assert_select "input[type='radio'][name='difficulty'][hidden]", count: 0
    end
  end

  test "each difficulty option shows its multiplier and time reference" do
    get root_url

    assert_response :success
    assert_select ".player-option-meta", text: "Puntos ×1 · Referencia de tiempo 1:00"
    assert_select ".player-option-meta", text: "Puntos ×2 · Referencia de tiempo 3:00"
    assert_select ".player-option-meta", text: "Puntos ×3 · Referencia de tiempo 5:00"
  end

  test "the first visit screen shows the name card without the start over block" do
    cookies.delete("player_token")

    get new_player_url

    assert_response :success
    assert_select ".player-form-card h1.player-form-title", text: "Elegí tu nombre"
    assert_select ".player-form-card input[type='submit'][value='Empezar a jugar']"
    assert_select ".player-form-card input.player-form-input[aria-invalid]", count: 0
    assert_select ".player-form-reset", count: 0
  end

  test "the name field is described by a hint with the allowed length" do
    cookies.delete("player_token")

    get new_player_url

    assert_select "#player_name_hint", text: "De 3 a 20 caracteres"
    assert_select "input.player-form-input[aria-describedby='player_name_hint']"
  end

  test "a rejected name marks the input as invalid and points to the message" do
    cookies.delete("player_token")

    post player_path, params: { player: { name: blocked_names(:offensive_one).name } }

    assert_response :unprocessable_content
    assert_select "input.player-form-input.is-invalid[aria-invalid='true'][aria-describedby='player_name_hint player_name_error']"
    assert_select "#player_name_error.invalid-feedback.d-block", text: /no se puede usar/
  end

  test "a name already in use shows the visible message and the suggestion" do
    cookies.delete("player_token")

    post player_path, params: { player: { name: players(:ana).name } }

    assert_response :unprocessable_content
    assert_select "input.player-form-input.is-invalid[aria-invalid='true'][aria-describedby='player_name_hint player_name_error']"
    assert_select "#player_name_error.invalid-feedback.d-block", text: "Nombre ya está en uso"
    assert_select "button.player-form-suggestion", text: "Usar «Ana Fixture_2»"
  end

  test "the suggested name is offered as a link styled button" do
    cookies.delete("player_token")

    post player_path, params: { player: { name: players(:ana).name } }

    assert_response :unprocessable_content
    assert_select "form[action=?] button.btn-link.player-form-suggestion", player_path, text: "Usar «Ana Fixture_2»"
  end

  test "the name screen of an identified player offers starting over" do
    get edit_player_url

    assert_response :success
    assert_select ".player-form-card h1.player-form-title", text: "Cambiar de nombre"
    assert_select ".player-form-reset .player-form-reset-text", text: /no se recupera/
    assert_select ".player-form-reset a.btn-outline-danger[href=?]", new_player_reset_path, text: "Empezar como otro jugador"
  end
end
