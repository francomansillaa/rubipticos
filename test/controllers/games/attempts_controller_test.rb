require "test_helper"

class Games::AttemptsControllerTest < ActionDispatch::IntegrationTest
  test "a correct guess solves the game and shows the explanation" do
    game = start_new_game("Jugadora Acierto")

    post game_attempts_path(game), params: { attempt: { guess: "  #{game.cryptic.answer.downcase}  " } }
    assert_redirected_to game_path(game)

    follow_redirect!
    assert_includes response.body, game.cryptic.explanation
    assert game.reload.solved?
  end

  test "a wrong attempt that is not the fifth shows the remaining attempts and does not reveal the answer" do
    game = start_new_game("Jugadora Falla")

    post game_attempts_path(game), params: { attempt: { guess: "nosoylarespuesta" } }

    follow_redirect!
    assert_not_includes response.body, game.cryptic.answer
    assert_not_includes response.body, game.cryptic.explanation
    assert game.reload.in_progress?
    assert_equal 1, game.attempts_count
  end

  test "the fifth wrong attempt surrenders the game and reveals the answer" do
    game = start_new_game("Jugadora Rendida")

    4.times { post game_attempts_path(game), params: { attempt: { guess: "nosoylarespuesta" } } }
    post game_attempts_path(game), params: { attempt: { guess: "nosoylarespuesta" } }

    follow_redirect!
    assert_includes response.body, game.cryptic.answer
    assert_includes response.body, game.cryptic.explanation
    assert game.reload.surrendered?
    assert_equal 0, game.points
  end

  test "a blank guess is rejected and does not consume an attempt" do
    game = start_new_game("Jugadora Vacia")

    post game_attempts_path(game), params: { attempt: { guess: "   " } }
    assert_redirected_to game_path(game)

    assert_equal 0, game.reload.attempts_count
  end

  test "a guess with numbers is rejected with an alert and does not consume an attempt" do
    game = start_new_game("Jugadora Numeros")

    post game_attempts_path(game), params: { attempt: { guess: "auto43" } }
    assert_redirected_to game_path(game)

    follow_redirect!
    assert_includes response.body, "Respuesta no puede contener números"
    assert_not_includes response.body, game.cryptic.answer
    assert_equal 0, game.reload.attempts_count
    assert game.in_progress?
  end

  test "an attempt on a pending game is rejected" do
    post player_path, params: { player: { name: "Jugadora Pendiente" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    post game_attempts_path(game), params: { attempt: { guess: "mora" } }

    follow_redirect!
    assert_select ".alert-danger"
    assert game.reload.pending?
  end

  test "a player cannot submit an attempt on another player's game" do
    game = start_new_game("Jugadora Dueña")

    cookies[:player_token] = "#{cookies[:player_token]}tampered"
    post player_path, params: { player: { name: "Jugadora Intrusa" } }

    post game_attempts_path(game), params: { attempt: { guess: "mora" } }
    assert_response :not_found
    assert game.reload.in_progress?
    assert_equal 0, game.attempts_count
  end

  test "an attempt on an already solved game shows the alert and creates no attempt" do
    game = start_new_game("Jugadora Resuelta")
    game.solve!

    post game_attempts_path(game), params: { attempt: { guess: "mora" } }

    follow_redirect!
    assert_select ".alert-danger"
    assert_equal 0, game.reload.attempts_count
  end

  test "an attempt on an already surrendered game shows the alert and creates no attempt" do
    game = start_new_game("Jugadora Entregada")
    game.surrender!

    post game_attempts_path(game), params: { attempt: { guess: "mora" } }

    follow_redirect!
    assert_select ".alert-danger"
    assert_equal 0, game.reload.attempts_count
  end

  test "the answer never appears in the response body after a failed attempt while the game is in progress" do
    game = start_new_game("Jugadora Filtracion")

    3.times do
      post game_attempts_path(game), params: { attempt: { guess: "nosoylarespuesta" } }
      follow_redirect!
      assert_not_includes response.body, game.cryptic.answer
    end
  end

  test "an attempt param that is not a hash is rejected with bad request and creates no attempt" do
    game = start_new_game("Jugadora Parametro")

    assert_no_difference "Attempt.count" do
      post game_attempts_path(game), params: { attempt: "texto" }
    end

    assert_response :bad_request
    assert_equal 0, game.reload.attempts_count
    assert game.in_progress?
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
