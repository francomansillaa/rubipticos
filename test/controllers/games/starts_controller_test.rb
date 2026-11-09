require "test_helper"

class Games::StartsControllerTest < ActionDispatch::IntegrationTest
  test "pressing Jugar reveals the statement and starts the timer" do
    post player_path, params: { player: { name: "Jugadora Reveal" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    get game_path(game)
    assert_not_includes response.body, game.cryptic.statement

    post game_start_path(game)
    assert_redirected_to game_path(game)

    game.reload
    assert game.in_progress?
    assert_not_nil game.started_at

    follow_redirect!
    assert_includes response.body, game.cryptic.statement
  end

  test "pressing Jugar twice does not change started_at" do
    post player_path, params: { player: { name: "Jugadora Doble" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    post game_start_path(game)
    first_started_at = game.reload.started_at

    post game_start_path(game)
    assert_equal first_started_at, game.reload.started_at
  end

  test "a player cannot start another player's game" do
    post player_path, params: { player: { name: "Jugadora Dueña" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    cookies[:player_token] = "#{cookies[:player_token]}tampered"
    post player_path, params: { player: { name: "Jugadora Intrusa" } }

    post game_start_path(game)
    assert_response :not_found
    assert game.reload.pending?
  end
end
