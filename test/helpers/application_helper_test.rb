require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "formats zero seconds" do
    assert_equal "0:00", format_duration(0)
  end

  test "formats a duration under a minute" do
    assert_equal "0:59", format_duration(59)
  end

  test "formats exactly one minute" do
    assert_equal "1:00", format_duration(60)
  end

  test "formats ten minutes" do
    assert_equal "10:00", format_duration(600)
  end

  test "formats just under an hour" do
    assert_equal "59:59", format_duration(3599)
  end

  test "formats exactly one hour" do
    assert_equal "1:00:00", format_duration(3600)
  end

  test "formats over an hour with minutes and seconds" do
    assert_equal "1:02:05", format_duration(3725)
  end
end
