require "test_helper"

class DifficultySettingTest < ActiveSupport::TestCase
  test "valid with multiplier and correct reference time" do
<<<<<<< Updated upstream
    # Usamos .build sobre un objeto válido existente o validamos la instancia recuperada
=======
>>>>>>> Stashed changes
    setting = difficulty_settings(:medio)
    assert setting.valid?
  end

  test "requires unique difficulty" do
    duplicate = DifficultySetting.new(difficulty: :facil, multiplier: 1.5, reference_seconds: 90)
    assert_not duplicate.valid?
  end

  test "validates multiplier is greater than 0 and less than or equal to 5" do
    invalid_low = DifficultySetting.new(difficulty: :avanzado, multiplier: 0, reference_seconds: 100)
    invalid_high = DifficultySetting.new(difficulty: :avanzado, multiplier: 5.5, reference_seconds: 100)

    assert_not invalid_low.valid?
    assert_not invalid_high.valid?
  end
end
