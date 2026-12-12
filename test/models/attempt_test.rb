require "test_helper"

class AttemptTest < ActiveSupport::TestCase
  test "creating an attempt increments the game attempts_count" do
    player = Player.create!(token: "attempt-test-token", name: "Attempt Tester")
    game = Game.create!(player: player, cryptic_id: cryptics(:facil).id)

    game.attempts.create!(guess: "first guess")
    assert_equal(1, game.reload.attempts_count)

    game.attempts.create!(guess: "second guess")
    assert_equal(2, game.reload.attempts_count)
  end

  test "strips leading and trailing spaces from the guess before saving" do
    game = games(:diego_facil)
    attempt = game.attempts.create!(guess: "  mora  ")

    assert_equal "mora", attempt.guess
  end

  test "an empty guess is invalid" do
    attempt = Attempt.new(game: games(:diego_facil), guess: "")

    assert_not attempt.valid?
    assert_includes attempt.errors[:guess], "no puede estar en blanco"
  end

  test "a guess made only of spaces is invalid" do
    attempt = Attempt.new(game: games(:diego_facil), guess: "   ")

    assert_not attempt.valid?
    assert_includes attempt.errors[:guess], "no puede estar en blanco"
  end

  test "a guess made only of punctuation is invalid" do
    attempt = Attempt.new(game: games(:diego_facil), guess: "¿-, .!?")

    assert_not attempt.valid?
    assert_includes attempt.errors[:guess], "no puede estar en blanco"
  end

  test "a guess with letters is valid even surrounded by punctuation" do
    attempt = Attempt.new(game: games(:diego_facil), guess: "¿mora?")

    assert attempt.valid?
  end

  test "a guess with digits at the end is invalid" do
    attempt = Attempt.new(game: games(:diego_facil), guess: "auto43")

    assert_not attempt.valid?
    assert_equal [ "no puede contener números" ], attempt.errors[:guess]
  end

  test "a guess with digits in the middle is invalid" do
    attempt = Attempt.new(game: games(:diego_facil), guess: "au43to")

    assert_not attempt.valid?
    assert_equal [ "no puede contener números" ], attempt.errors[:guess]
  end

  test "a guess made only of digits reports only the digits error" do
    attempt = Attempt.new(game: games(:diego_facil), guess: "1234")

    assert_not attempt.valid?
    assert_equal [ "no puede contener números" ], attempt.errors[:guess]
    assert_not_includes attempt.errors[:guess], "no puede estar en blanco"
  end

  test "a guess with numeric characters other than ascii digits is invalid" do
    [ "au²to", "au４３to" ].each do |guess|
      attempt = Attempt.new(game: games(:diego_facil), guess: guess)

      assert_not attempt.valid?, "#{guess} should be invalid"
      assert_equal [ "no puede contener números" ], attempt.errors[:guess]
    end
  end
end
