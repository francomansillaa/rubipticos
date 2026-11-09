require "test_helper"

class PlayerIdentificationTest < ActionDispatch::IntegrationTest
  test "a new visitor chooses a name and keeps the same player across requests" do
    get root_url
    assert_redirected_to new_player_path

    post player_path, params: { player: { name: "Ada Lovelace" } }
    assert_redirected_to root_path

    player = Player.find_by(name: "Ada Lovelace")
    assert_not_nil player

    get root_url
    assert_response :success
    assert_match player.name, response.body
  end

  test "a tampered player cookie is treated as a new visitor" do
    post player_path, params: { player: { name: "Grace Hopper" } }
    assert_redirected_to root_path

    cookies[:player_token] = "#{cookies[:player_token]}tampered"

    get root_url
    assert_redirected_to new_player_path
  end

  test "a player who already has a name is redirected to root instead of choosing another one" do
    post player_path, params: { player: { name: "Katherine Johnson" } }
    token = cookies[:player_token]

    assert_no_difference "Player.count" do
      get new_player_path
      assert_redirected_to root_path

      post player_path, params: { player: { name: "Someone Else" } }
      assert_redirected_to root_path
    end

    assert_equal token, cookies[:player_token]
  end
end
