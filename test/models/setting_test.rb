require "test_helper"

class SettingTest < ActiveSupport::TestCase
  test "validates http/https format of source_url when present" do
    setting = Setting.new(source_url: "")
    assert setting.valid?

    setting.source_url = "ftp://example.com"
    assert_not setting.valid?

    setting.source_url = "https://example.com/v1/cryptics.json"
    assert setting.valid?
  end
end
