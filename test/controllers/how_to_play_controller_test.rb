require "test_helper"

class HowToPlayControllerTest < ActionDispatch::IntegrationTest
  test "renders one card for each cryptic type" do
    get how_to_play_path

    assert_response :success
    assert_select ".how-to-play-types .how-to-play-type", count: Cryptic::CRYPTIC_TYPES.size
  end
end
