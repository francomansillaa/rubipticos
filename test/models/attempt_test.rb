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
end
