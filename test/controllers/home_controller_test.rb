require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "visitor without a player is redirected to choose a name" do
    get root_url
    assert_redirected_to new_player_path
  end

  test "get root with a player succeeds" do
    post player_path, params: { player: { name: "Ada Lovelace" } }

    get root_url
    assert_response :success
  end
end
