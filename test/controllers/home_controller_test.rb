require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  include CrypticBuilderTestHelper

  test "no daily cryptic card is shown when there is no cryptic eligible for today" do
    post player_path, params: { player: { name: "Jugadora Sin Diario" } }

    get root_url
    assert_not_includes response.body, "Críptico del día"
  end

  test "the daily cryptic card shows a play button when the player has not played it" do
    create_cryptic!(source_id: "daily-home-1", answer: "MATE", daily_eligible: true)
    post player_path, params: { player: { name: "Jugadora Tarjeta 1" } }

    get root_url

    assert_includes response.body, "Críptico del día"
    assert_select "form[action=?]", daily_game_path
  end

  test "the daily cryptic card shows a message to come back tomorrow when the player already played it" do
    daily_cryptic = create_cryptic!(source_id: "daily-home-2", answer: "MATE", daily_eligible: true)
    post player_path, params: { player: { name: "Jugadora Tarjeta 2" } }
    player = Player.find_by!(name: "Jugadora Tarjeta 2")
    player.games.create!(cryptic: daily_cryptic, status: :solved, started_at: Time.current, finished_at: Time.current)

    get root_url

    assert_select "form[action=?]", daily_game_path, count: 0
    assert_includes response.body, "Ya jugaste el críptico de hoy. Volvé mañana."
  end

  test "visitor without a player is redirected to choose a name" do
    get root_url
    assert_redirected_to new_player_path
  end

  test "get root with a player succeeds" do
    post player_path, params: { player: { name: "Ada Lovelace" } }

    get root_url
    assert_response :success
  end

  test "a player with a pending game is redirected to it with a notice" do
    post player_path, params: { player: { name: "Jugadora Casa Uno" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    get root_url
    assert_redirected_to game_path(game)

    follow_redirect!
    assert_select ".alert-success", text: "Ya tenías una partida sin terminar. Te llevamos ahí."
  end

  test "a player with an in-progress game is redirected to it with a notice" do
    post player_path, params: { player: { name: "Jugadora Casa Dos" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last
    post game_start_path(game)

    get root_url
    assert_redirected_to game_path(game)

    follow_redirect!
    assert_select ".alert-success", text: "Ya tenías una partida sin terminar. Te llevamos ahí."
  end

  test "a player whose only game is finished sees the home page normally" do
    post player_path, params: { player: { name: "Jugadora Casa Tres" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last
    post game_start_path(game)
    game.solve!

    get root_url
    assert_response :success
  end

  test "the home page includes the chatbot panel" do
    post player_path, params: { player: { name: "Jugadora Chatbot" } }

    get root_url

    assert_select "[data-controller='chatbot']"
  end

  test "another player's open game does not redirect a different player" do
    post player_path, params: { player: { name: "Jugadora Casa Cuatro" } }
    post games_path, params: { difficulty: "facil" }

    cookies.delete("player_token")
    post player_path, params: { player: { name: "Jugadora Casa Cinco" } }

    get root_url
    assert_response :success
  end

  test "shows welcome text when configured" do
    Setting.current.update!(welcome_text: "¡Bienvenidos al desafío diario de palabras!")
    post player_path, params: { player: { name: "Jugadora Bienvenida" } }

    get root_url

    assert_response :success
    assert_select "p.lead", text: "¡Bienvenidos al desafío diario de palabras!"
  end

  test "does not render welcome text block when blank" do
    Setting.current.update!(welcome_text: "")
    post player_path, params: { player: { name: "Ana" } }

    get root_url

    assert_response :success
    assert_select "p.lead", count: 0
  end
end
