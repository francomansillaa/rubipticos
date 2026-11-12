require "test_helper"

class Games::AnswerConfidentialityTest < ActionDispatch::IntegrationTest
  test "the answer is absent from a pending game page, case and accent insensitive" do
    game = game_for("Jugadora Secreto Uno", status: :pending)

    get game_path(game)

    assert_answer_absent(response.body, game)
  end

  test "the answer is absent from an in-progress game page, case and accent insensitive" do
    game = game_for("Jugadora Secreto Dos", status: :in_progress, started_at: Time.current)

    get game_path(game)

    assert_answer_absent(response.body, game)
  end

  test "the answer is absent after requesting all hints, case and accent insensitive" do
    game = game_for("Jugadora SecretoTres", status: :in_progress, started_at: Time.current)

    4.times { post game_hints_path(game) }
    follow_redirect!

    assert_equal 4, game.reload.hints_used
    assert_answer_absent(response.body, game)
  end

  private
    def game_for(player_name, **attributes)
      post player_path, params: { player: { name: player_name } }
      player = Player.find_by!(name: player_name)
      player.games.create!(cryptic: confidential_cryptic, **attributes)
    end

    def confidential_cryptic
      Cryptic.create!(
        source_id: "confidentiality-anagrama-01",
        statement: "La palabra odepipelelarap revuelta da una figura",
        enumeration: "(14)",
        answer: "PARALELEPIPEDO",
        definitions: [ "una figura" ],
        indicators: [ "revuelta" ],
        material: [ "odepipelelarap" ],
        cryptic_type: "anagrama",
        difficulty: "facil",
        hint: "Pensá en un cuerpo geométrico de seis caras.",
        explanation: "odepipelelarap reordenada es PARALELEPIPEDO.",
        author: "Cátedra"
      )
    end

    def assert_answer_absent(body, game)
      normalized_body = AnswerNormalizer.call(body)
      assert_not_includes normalized_body, AnswerNormalizer.call(game.cryptic.answer)
    end
end
