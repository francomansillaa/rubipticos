require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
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
    assert_select ".alert-info", text: "Ya tenías una partida sin terminar. Te llevamos ahí."
  end

  test "a player with an in-progress game is redirected to it with a notice" do
    post player_path, params: { player: { name: "Jugadora Casa Dos" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last
    post game_start_path(game)

    get root_url
    assert_redirected_to game_path(game)

    follow_redirect!
    assert_select ".alert-info", text: "Ya tenías una partida sin terminar. Te llevamos ahí."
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

  test "another player's open game does not redirect a different player" do
    post player_path, params: { player: { name: "Jugadora Casa Cuatro" } }
    post games_path, params: { difficulty: "facil" }

    cookies[:player_token] = "#{cookies[:player_token]}tampered"
    post player_path, params: { player: { name: "Jugadora Casa Cinco" } }

    get root_url
    assert_response :success
  end
end
