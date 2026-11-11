require "test_helper"

class DifficultySettingTest < ActiveSupport::TestCase
  test "valid with multiplier and correct reference time" do
    setting = difficulty_settings(:medio)
    assert setting.valid?
  end

  test "requires unique difficulty" do
    duplicate = DifficultySetting.new(difficulty: :facil, multiplier: 1.5, reference_seconds: 90)
    assert_not duplicate.valid?
    assert_includes duplicate.errors.attribute_names, :difficulty
  end

  test "validates multiplier is greater than 0 and less than or equal to 5" do
    invalid_low = DifficultySetting.new(difficulty: :avanzado, multiplier: 0, reference_seconds: 100)
    invalid_high = DifficultySetting.new(difficulty: :avanzado, multiplier: 5.5, reference_seconds: 100)

    invalid_low.valid?
    invalid_high.valid?

    assert_includes invalid_low.errors.attribute_names, :multiplier
    assert_includes invalid_high.errors.attribute_names, :multiplier
  end
end
