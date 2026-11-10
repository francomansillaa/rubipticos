require "test_helper"

class CrypticTypeScoreTest < ActiveSupport::TestCase
  test "valid with cryptic_type and valid points" do
    score = cryptic_type_scores(:doble_definicion)
    assert score.valid?
  end

  test "requires unique cryptic_type" do
    duplicate = CrypticTypeScore.new(cryptic_type: :anagrama, points: 200)
    assert_not duplicate.valid?
  end

  test "validates points range between 10 and 1000" do
    invalid_low = CrypticTypeScore.new(cryptic_type: :finales, points: 5)
    invalid_high = CrypticTypeScore.new(cryptic_type: :finales, points: 1500)

    assert_not invalid_low.valid?
    assert_not invalid_high.valid?
  end
end
