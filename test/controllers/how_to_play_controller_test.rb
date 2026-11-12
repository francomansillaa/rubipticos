require "test_helper"

class HowToPlayControllerTest < ActionDispatch::IntegrationTest
  test "renders how to play page" do
    get how_to_play_url
    assert_response :success
  end
end
