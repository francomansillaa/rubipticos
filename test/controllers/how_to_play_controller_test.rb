require "test_helper"

class HowToPlayControllerTest < ActionDispatch::IntegrationTest
  test "renders how to play page" do
    get how_to_play_url
    assert_response :success
  end
  test "shows how to play page with all cryptic types" do
    get how_to_play_path

    assert_response :success
    assert_select ".card", minimum: Cryptic::CRYPTIC_TYPES.size
  end
end
