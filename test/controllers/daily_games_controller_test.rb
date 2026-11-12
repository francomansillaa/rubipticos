require "test_helper"

class DailyGamesControllerTest < ActionDispatch::IntegrationTest
  include CrypticBuilderTestHelper

  test "a player is redirected to a pending daily game" do
    create_cryptic!(source_id: "daily-controller-1", answer: "MATE", daily_eligible: true)
    post player_path, params: { player: { name: "Jugadora Diaria Uno" } }

    post daily_game_path

    game = Game.last
    assert_redirected_to game_path(game)
    assert game.pending?
    assert game.daily?
  end

  test "a visitor without a player is redirected to choose a name" do
    post daily_game_path
    assert_redirected_to new_player_path
  end

  test "requesting it again resumes the open daily game instead of creating another one" do
    create_cryptic!(source_id: "daily-controller-2", answer: "MATE", daily_eligible: true)
    post player_path, params: { player: { name: "Jugadora Diaria Dos" } }
    post daily_game_path
    game = Game.last

    assert_no_difference "Game.count" do
      post daily_game_path
    end
    assert_redirected_to game_path(game)
  end

  test "shows a clear message when there is no daily cryptic" do
    post player_path, params: { player: { name: "Jugadora Diaria Tres" } }

    post daily_game_path

    assert_redirected_to root_path
    follow_redirect!
    assert_select ".alert", text: "Hoy no hay críptico del día."
  end

  test "shows a clear message when the player already played today's cryptic" do
    daily_cryptic = create_cryptic!(source_id: "daily-controller-4", answer: "MATE", daily_eligible: true)
    post player_path, params: { player: { name: "Jugadora Diaria 4" } }
    player = Player.find_by!(name: "Jugadora Diaria 4")
    player.games.create!(cryptic: daily_cryptic, status: :solved, started_at: Time.current, finished_at: Time.current)

    post daily_game_path

    assert_redirected_to root_path
    follow_redirect!
    assert_select ".alert", text: "Ya jugaste el críptico del día."
  end
end
