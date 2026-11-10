require "test_helper"

class GamesControllerTest < ActionDispatch::IntegrationTest
  test "a player choosing a difficulty is redirected to a pending game" do
    post player_path, params: { player: { name: "Jugadora Uno" } }

    post games_path, params: { difficulty: "facil" }

    game = Game.last
    assert_redirected_to game_path(game)
    assert game.pending?
    assert_nil game.started_at
    assert_equal "facil", game.cryptic.difficulty
  end

  test "a visitor without a player is redirected to choose a name" do
    post games_path, params: { difficulty: "facil" }
    assert_redirected_to new_player_path
  end

  test "choosing a difficulty again resumes the open game instead of creating another one" do
    post player_path, params: { player: { name: "Jugadora Seis" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    assert_no_difference "Game.count" do
      post games_path, params: { difficulty: "medio" }
    end
    assert_redirected_to game_path(game)

    follow_redirect!
    assert_select ".alert-info", text: "Ya tenías una partida sin terminar. Te llevamos ahí."
  end

  test "starting a game with no cryptics left shows a clear message" do
    post player_path, params: { player: { name: "Jugadora Dos" } }

    post games_path, params: { difficulty: "avanzado" }
    game = Game.last
    assert_redirected_to game_path(game)
    game.update!(status: :solved, finished_at: Time.current)

    post games_path, params: { difficulty: "avanzado" }
    assert_redirected_to root_path
    follow_redirect!
    assert_select ".alert", text: "No quedan crípticos disponibles para esa dificultad."
  end

  test "starting a game with an invalid difficulty shows a clear message" do
    post player_path, params: { player: { name: "Jugadora Tres" } }

    post games_path, params: { difficulty: "imposible" }
    assert_redirected_to root_path
    follow_redirect!
    assert_select ".alert", text: "Elegí una dificultad válida."
  end

  test "a pending game shows the difficulty and a play button, with no statement" do
    post player_path, params: { player: { name: "Jugadora Cuatro" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    get game_path(game)
    assert_response :success
    assert_includes response.body, "Jugar"
    assert_not_includes response.body, game.cryptic.statement
  end

  test "only the owning player can see their game" do
    post player_path, params: { player: { name: "Jugadora Cuatro" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    cookies[:player_token] = "#{cookies[:player_token]}tampered"
    post player_path, params: { player: { name: "Jugadora Cinco" } }

    get game_path(game)
    assert_response :not_found
  end

  test "an in-progress game shows the surrender button with a confirmation prompt" do
    post player_path, params: { player: { name: "Jugadora Rendicion" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last
    post game_start_path(game)

    get game_path(game)
    assert_select "form[action=?] button[type=submit][data-turbo-confirm]", game_surrender_path(game)
  end

  test "a pending game does not show the surrender button" do
    post player_path, params: { player: { name: "Jugadora Pendiente" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    get game_path(game)
    assert_select "form[action=?]", game_surrender_path(game), count: 0
  end

  test "a finished game does not show the surrender button" do
    post player_path, params: { player: { name: "Jugadora Terminada" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last
    post game_start_path(game)
    game.solve!

    get game_path(game)
    assert_select "form[action=?]", game_surrender_path(game), count: 0
  end
end
