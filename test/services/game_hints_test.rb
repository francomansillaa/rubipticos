require "test_helper"

class GameHintsTest < ActiveSupport::TestCase
  test "no hints are revealed before any is requested" do
    game = games(:diego_facil)

    assert_empty GameHints.new(game).revealed
  end

  test "the first hint reveals the cryptic type translated to spanish" do
    game = games(:diego_facil)
    game.request_hint!

    hint = GameHints.new(game).revealed.first
    assert_equal "Anagrama", hint.body
  end

  test "revealed grows with hints_used and never exceeds it" do
    game = games(:diego_facil)
    3.times { game.request_hint! }

    hints = GameHints.new(game).revealed
    assert_equal [ 1, 2, 3 ], hints.map(&:number)
  end

  test "can_request_more? is false once hints_used reaches the maximum" do
    game = games(:diego_facil)
    4.times { game.request_hint! }

    assert_not GameHints.new(game).can_request_more?
  end

  test "next_hint_number is hints_used plus one" do
    game = games(:diego_facil)
    game.request_hint!

    assert_equal 2, GameHints.new(game).next_hint_number
  end

  test "the statement is not highlighted before the second hint" do
    game = games(:diego_facil)
    game.request_hint!

    assert_equal game.cryptic.statement, GameHints.new(game).highlighted_statement
  end

  test "the definition is highlighted from the second hint onward" do
    game = games(:diego_facil)
    2.times { game.request_hint! }

    assert_includes GameHints.new(game).highlighted_statement, "hint-highlight--definition"
  end

  test "indicator and material are highlighted only from the third hint" do
    game = games(:diego_facil)
    2.times { game.request_hint! }
    highlighted_before = GameHints.new(game).highlighted_statement
    assert_not_includes highlighted_before, "hint-highlight--indicator"

    game.request_hint!
    highlighted_after = GameHints.new(game).highlighted_statement
    assert_includes highlighted_after, "hint-highlight--indicator"
  end

  test "a double definition cryptic shows a notice instead of indicator and material on the third hint" do
    game = double_definition_game
    3.times { game.request_hint! }

    hints = GameHints.new(game).revealed
    assert_equal I18n.t("games.hints.double_definition_notice"), hints.third.body
  end

  test "a double definition cryptic keeps the definitions highlighted on the third hint" do
    game = double_definition_game
    3.times { game.request_hint! }

    assert_includes GameHints.new(game).highlighted_statement, "hint-highlight--definition"
  end

  private
    def double_definition_game
      player = Player.create!(token: "game-hints-#{SecureRandom.hex(4)}", name: "Jugador Doble")
      cryptic = Cryptic.create!(
        source_id: "game-hints-#{SecureRandom.hex(4)}",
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
