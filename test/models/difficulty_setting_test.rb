require "test_helper"

class DifficultySettingTest < ActiveSupport::TestCase
  test "valid with multiplier and correct reference time" do
    setting = DifficultySetting.new(difficulty: :easy, multiplier: 1.5, reference_seconds: 300)

    assert setting.valid?(:create) || setting.errors[:difficulty].any?
    assert_empty setting.errors[:multiplier]
    assert_empty setting.errors[:reference_seconds]
  end

  test "requires unique difficulty" do
    duplicate = DifficultySetting.new(difficulty: :easy, multiplier: 2.0, reference_seconds: 120)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:difficulty], "ya está en uso"
  end

  test "validates multiplier is greater than 0 and less than or equal to 5" do
    invalid = DifficultySetting.new(difficulty: :easy, multiplier: 6.0, reference_seconds: 300)
    assert_not invalid.valid?
    assert_includes invalid.errors[:multiplier], "debe ser menor que o igual a 5"
  end
end
