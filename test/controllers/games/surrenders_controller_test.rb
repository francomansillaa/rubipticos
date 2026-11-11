require "test_helper"

class Games::SurrendersControllerTest < ActionDispatch::IntegrationTest
  test "surrendering an in-progress game ends it with no points and shows the answer and explanation" do
    game = start_new_game("Jugadora Rendida")

    post game_surrender_path(game)
    assert_redirected_to game_path(game)

    game.reload
    assert game.surrendered?
    assert_equal 0, game.points
    assert_not_nil game.finished_at

    follow_redirect!
    assert_includes response.body, game.cryptic.answer
    assert_includes response.body, game.cryptic.explanation
  end

  test "the answer does not appear in the page while the game is in progress" do
    game = start_new_game("Jugadora Secreta")

    get game_path(game)
    assert_not_includes response.body, game.cryptic.answer
  end

  test "surrendering a pending game does not change anything" do
    post player_path, params: { player: { name: "Jugadora Pendiente" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    post game_surrender_path(game)

    follow_redirect!
    assert_not_includes response.body, "alert-danger"
    assert game.reload.pending?
  end

  test "surrendering an already solved game does not change anything" do
    game = start_new_game("Jugadora Resuelta")
    game.solve!

    post game_surrender_path(game)

    follow_redirect!
    assert_not_includes response.body, "alert-danger"
    assert game.reload.solved?
  end

  test "surrendering an already surrendered game does not change finished_at" do
    game = start_new_game("Jugadora Entregada")
    game.surrender!
    first_finished_at = game.reload.finished_at

    post game_surrender_path(game)

    follow_redirect!
    assert_not_includes response.body, "alert-danger"
    assert_equal first_finished_at, game.reload.finished_at
  end

  test "a second surrender request on the same game does not change finished_at" do
    game = start_new_game("Jugadora Doble")

    post game_surrender_path(game)
    first_finished_at = game.reload.finished_at

    post game_surrender_path(game)
    assert_equal first_finished_at, game.reload.finished_at
  end

  test "a player cannot surrender another player's game" do
    game = start_new_game("Jugadora Dueña")

    cookies[:player_token] = "#{cookies[:player_token]}tampered"
    post player_path, params: { player: { name: "Jugadora Intrusa" } }

    post game_surrender_path(game)
    assert_response :not_found
    assert game.reload.in_progress?
  end

  test "surrendering does not touch hints_used or attempts_count" do
    game = start_new_game("Jugadora Contadores")
    post game_hints_path(game)
    post game_attempts_path(game), params: { attempt: { guess: "nosoylarespuesta" } }
    game.reload
    hints_used = game.hints_used
    attempts_count = game.attempts_count

    post game_surrender_path(game)

    game.reload
    assert_equal hints_used, game.hints_used
    assert_equal attempts_count, game.attempts_count
  end

  private
    def start_new_game(player_name)
      post player_path, params: { player: { name: player_name } }
      post games_path, params: { difficulty: "facil" }
      game = Game.last
      post game_start_path(game)
      game.reload
    end
end
