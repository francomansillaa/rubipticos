require "test_helper"

class Games::HintsControllerTest < ActionDispatch::IntegrationTest
  test "requesting the four hints in order reveals them one by one" do
    game = anagram_game_for("Jugadora Pistas")

    post game_hints_path(game)
    follow_redirect!
    assert_includes response.body, "Anagrama"
    assert_equal 1, game.reload.hints_used

    post game_hints_path(game)
    follow_redirect!
    assert_includes response.body, "hint-highlight--definition"
    assert_equal 2, game.reload.hints_used

    post game_hints_path(game)
    follow_redirect!
    assert_includes response.body, "hint-highlight--indicator"
    assert_includes response.body, "hint-highlight--material"
    assert_equal 3, game.reload.hints_used

    post game_hints_path(game)
    follow_redirect!
    assert_includes response.body, game.cryptic.hint
    assert_equal 4, game.reload.hints_used
  end

  test "a fifth hint request does not change anything" do
    game = start_new_game("Jugadora Limite")
    4.times { post game_hints_path(game) }

    post game_hints_path(game)
    assert_redirected_to game_path(game)
    assert_equal 4, game.reload.hints_used
  end

  test "a hint request on a pending game does not change anything" do
    post player_path, params: { player: { name: "Jugadora Pendiente" } }
    post games_path, params: { difficulty: "facil" }
    game = Game.last

    post game_hints_path(game)

    follow_redirect!
    assert_not_includes response.body, "alert-danger"
    assert_equal 0, game.reload.hints_used
    assert game.pending?
  end

  test "a hint request on a solved game does not change anything" do
    game = start_new_game("Jugadora Resuelta")
    game.solve!

    post game_hints_path(game)

    follow_redirect!
    assert_not_includes response.body, "alert-danger"
    assert_equal 0, game.reload.hints_used
  end

  test "a hint request on a surrendered game does not change anything" do
    game = start_new_game("Jugadora Entregada")
    game.surrender!

    post game_hints_path(game)

    follow_redirect!
    assert_not_includes response.body, "alert-danger"
    assert_equal 0, game.reload.hints_used
  end

  test "a player cannot request a hint on another player's game" do
    game = start_new_game("Jugadora Dueña")

    cookies[:player_token] = "#{cookies[:player_token]}tampered"
    post player_path, params: { player: { name: "Jugadora Intrusa" } }

    post game_hints_path(game)
    assert_response :not_found
    assert_equal 0, game.reload.hints_used
  end

  test "a request with the Turbo-Frame header returns the matching frame" do
    game = start_new_game("Jugadora Frame")
    frame_id = ActionView::RecordIdentifier.dom_id(game, :hints)

    post game_hints_path(game), headers: { "Turbo-Frame" => frame_id }
    follow_redirect!

    assert_select "turbo-frame##{frame_id}"
  end

  test "a double definition cryptic shows a notice instead of indicator and material on the third hint" do
    game = double_definition_game_for("Jugadora Doble")

    3.times { post game_hints_path(game) }
    follow_redirect!

    assert_includes response.body, I18n.t("games.hints.double_definition_notice")
    assert_includes response.body, "hint-highlight--definition"
    assert_not_includes response.body, "hint-highlight--indicator"
  end

  test "the answer never appears in the response body after a hint while the game is in progress" do
    game = start_new_game("Jugadora Secreta")

    4.times do
      post game_hints_path(game)
      follow_redirect!
      assert_not_includes response.body, game.cryptic.answer
    end
  end

  private
    def start_new_game(player_name)
      post player_path, params: { player: { name: player_name } }
      post games_path, params: { difficulty: "facil" }
      game = Game.last
      post game_start_path(game)
      game.reload
    end

    def anagram_game_for(player_name)
      post player_path, params: { player: { name: player_name } }
      player = Player.find_by!(name: player_name)
      cryptic = Cryptic.create!(
        source_id: "hints-controller-#{SecureRandom.hex(4)}",
        statement: "Amor loco da una fruta del bosque",
        enumeration: "(4)",
        answer: "MORA",
        definitions: [ "una fruta del bosque" ],
        indicators: [ "loco" ],
        material: [ "Amor" ],
        cryptic_type: "anagrama",
        difficulty: "facil",
        hint: "Reordená las letras de la primera palabra.",
        explanation: "loco indica anagrama: AMOR reordenada es MORA."
      )
      player.games.create!(cryptic: cryptic, status: :in_progress, started_at: Time.current)
    end

    def double_definition_game_for(player_name)
      post player_path, params: { player: { name: player_name } }
      player = Player.find_by!(name: player_name)
      cryptic = Cryptic.create!(
        source_id: "hints-controller-#{SecureRandom.hex(4)}",
        statement: "Golpe fuerte o bebida de malta",
        enumeration: "(5)",
        answer: "PUNCH",
        definitions: [ "Golpe fuerte", "bebida de malta" ],
        indicators: [],
        material: [],
        cryptic_type: "doble_definicion",
        difficulty: "facil",
        hint: "Pensá en inglés.",
        explanation: "PUNCH significa golpe y también es una bebida de malta."
      )
      player.games.create!(cryptic: cryptic, status: :in_progress, started_at: Time.current)
    end
end
