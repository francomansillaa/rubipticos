require "test_helper"

class SettingTest < ActiveSupport::TestCase
  test "accepts a blank source_url" do
    assert Setting.new(source_url: "").valid?
  end

  test "accepts http and https urls" do
    assert Setting.new(source_url: "https://example.com/v1/cryptics.json").valid?
    assert Setting.new(source_url: "http://example.com").valid?
  end

  test "rejects other schemes and text around the url" do
    [ "ftp://example.com", "texto https://example.com", "https://example.com texto" ].each do |value|
      assert_not Setting.new(source_url: value).valid?, value
    end
  end
end
