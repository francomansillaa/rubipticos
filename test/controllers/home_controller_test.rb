require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "get root without authentication succeeds" do
    get root_url
    assert_response :success
  end
end
