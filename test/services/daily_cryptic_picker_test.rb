require "test_helper"

class DailyCrypticPickerTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "returns nil when there are no eligible cryptics" do
    assert_nil DailyCrypticPicker.call(date: Date.current)
  end

  test "returns the same cryptic for the same date" do
    create_eligible_cryptics(3)

    first = DailyCrypticPicker.call(date: Date.current)
    second = DailyCrypticPicker.call(date: Date.current)

    assert_equal first, second
  end

  test "rotates between consecutive days" do
    create_eligible_cryptics(7)

    today_cryptic = travel_to(Date.current) { DailyCrypticPicker.call }
    tomorrow_cryptic = travel_to(Date.current + 1.day) { DailyCrypticPicker.call }

    assert_not_equal today_cryptic, tomorrow_cryptic
  end

  test "ignores inactive cryptics" do
    eligible = create_cryptic!(source_id: "daily-active", answer: "MATE", daily_eligible: true, active: true)
    create_cryptic!(source_id: "daily-inactive", answer: "TORO", daily_eligible: true, active: false)

    assert_equal eligible, DailyCrypticPicker.call(date: Date.current)
  end

  test "ignores cryptics that are not daily eligible" do
    eligible = create_cryptic!(source_id: "daily-eligible", answer: "MATE", daily_eligible: true, active: true)
    create_cryptic!(source_id: "daily-not-eligible", answer: "TORO", daily_eligible: false, active: true)

    assert_equal eligible, DailyCrypticPicker.call(date: Date.current)
  end

  private
    def create_eligible_cryptics(count)
      count.times do |index|
        create_cryptic!(source_id: "daily-rotation-#{index}", answer: "MATE", daily_eligible: true, active: true)
      end
    end
end
