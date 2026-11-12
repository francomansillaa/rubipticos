require "test_helper"

class Players::ResetsControllerTest < ActionDispatch::IntegrationTest
  test "a visitor without a player cannot reach the confirmation screen" do
    get new_player_reset_path
    assert_redirected_to new_player_path
  end

  test "confirming clears the cookie and lets a new player be created without deleting the previous one" do
    post player_path, params: { player: { name: "Jugadora Vieja" } }
    old_player = Player.find_by!(name: "Jugadora Vieja")

    post player_reset_path
    assert_redirected_to new_player_path
    assert_predicate cookies[:player_token], :blank?

    post player_path, params: { player: { name: "Jugadora Nueva" } }

    assert Player.exists?(old_player.id)
    assert_not_equal old_player.token, Player.find_by!(name: "Jugadora Nueva").token
  end
end
