require "test_helper"

class CrypticTypeScoreTest < ActiveSupport::TestCase
  test "valid with cryptic_type and valid points" do
    score = CrypticTypeScore.new(cryptic_type: :double_definition, points: 150)
    assert score.valid?
  end

  test "requires unique cryptic_type" do
    duplicate = CrypticTypeScore.new(cryptic_type: :anagram, points: 200)
    assert_not duplicate.valid?
  end

  test "validates points range between 10 and 1000" do
    invalid_low = CrypticTypeScore.new(cryptic_type: :finals, points: 5)
    invalid_high = CrypticTypeScore.new(cryptic_type: :finals, points: 1500)

    assert_not invalid_low.valid?
    assert_not invalid_high.valid?
  end
end
