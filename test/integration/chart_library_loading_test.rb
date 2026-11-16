require "test_helper"

class ChartLibraryLoadingTest < ActionDispatch::IntegrationTest
  test "the game pages do not load the chart library" do
    get how_to_play_path

    assert_response :success
    assert_no_match(/import "admin"/, response.body)
    assert_select "link[rel=modulepreload][href*=?]", "Chart.bundle", count: 0
    assert_select "link[rel=modulepreload][href*=?]", "chartkick", count: 0
  end

  test "the admin pages load the chart library through the admin entry point" do
    sign_in_as(users(:one))

    get admin_statistics_path

    assert_response :success
    assert_match(/import "admin"/, response.body)
  end
end
