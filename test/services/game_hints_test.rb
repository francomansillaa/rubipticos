require "test_helper"

class GameHintsTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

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

  test "a complete cryptic offers the four hints in order" do
    game = games(:diego_facil)

    assert_equal [ :type, :definition, :indicator_and_material, :help ], GameHints.new(game).available.map(&:key)
  end

  test "can_request_more? is false once hints_used reaches the available count" do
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

  test "a double definition cryptic offers three hints and the third one is the help" do
    game = double_definition_game
    hints = GameHints.new(game).available

    assert_equal 3, hints.size
    assert_equal [ :type, :definition, :help ], hints.map(&:key)
    assert_equal 3, hints.third.number
    assert_equal game.cryptic.hint, hints.third.body
  end

  test "a cryptic without help offers one hint less" do
    game = game_for(create_cryptic!(hint: nil))
    hints = GameHints.new(game).available

    assert_equal 3, hints.size
    assert_equal [ :type, :definition, :indicator_and_material ], hints.map(&:key)
  end

  test "a double definition cryptic keeps the definitions highlighted once the definition hint is revealed" do
    game = double_definition_game
    3.times { game.request_hint! }

    highlighted = GameHints.new(game).highlighted_statement
    assert_includes highlighted, "hint-highlight--definition"
    assert_not_includes highlighted, "hint-highlight--indicator"
  end

  private
    def double_definition_game
      game_for(double_definition_cryptic)
    end

    def double_definition_cryptic
      create_cryptic!(
        statement: "Golpe fuerte o bebida de malta",
        answer: "PUNCH",
        definitions: [ "Golpe fuerte", "bebida de malta" ],
        indicators: [],
        material: [],
        cryptic_type: "doble_definicion",
        difficulty: "facil",
        hint: "Pensá en inglés.",
        explanation: "PUNCH significa golpe y también es una bebida de malta."
      )
    end

    def game_for(cryptic)
      player = Player.create!(token: "game-hints-#{SecureRandom.hex(4)}", name: "Jugador Pistas")
      player.games.create!(cryptic: cryptic, status: :in_progress, started_at: Time.current)
    end
end
