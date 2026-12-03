require "test_helper"

class ScoreCalculatorTest < ActiveSupport::TestCase
  test "medium cryptic solved late with one hint and a four day streak" do
    points = ScoreCalculator.call(base_points: 200, reference_seconds: 180, elapsed_seconds: 240, hints_used: 1, streak_days: 4)

    assert_equal 144, points
  end

  test "medium cryptic solved within reference time without hints and a four day streak" do
    points = ScoreCalculator.call(base_points: 200, reference_seconds: 180, elapsed_seconds: 120, hints_used: 0, streak_days: 4)

    assert_equal 240, points
  end

  test "time factor is 1 when solved exactly at the reference time" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 0, streak_days: 0)

    assert_equal 1000, points
  end

  test "time factor is halved when it takes twice the reference time" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 200, hints_used: 0, streak_days: 0)

    assert_equal 500, points
  end

  test "time factor never drops below the 0.25 floor even after hours" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 60, elapsed_seconds: 36_000, hints_used: 0, streak_days: 0)

    assert_equal 250, points
  end

  test "hints factor for zero hints used" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 0, streak_days: 0)

    assert_equal 1000, points
  end

  test "hints factor for one hint used" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 1, streak_days: 0)

    assert_equal 800, points
  end

  test "hints factor for two hints used" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 2, streak_days: 0)

    assert_equal 600, points
  end

  test "hints factor for three hints used" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 3, streak_days: 0)

    assert_equal 400, points
  end

  test "hints factor for four hints used" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 4, streak_days: 0)

    assert_equal 200, points
  end

  test "streak factor for a one day streak" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 0, streak_days: 1)

    assert_equal 1050, points
  end

  test "streak factor for a two day streak" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 0, streak_days: 2)

    assert_equal 1100, points
  end

  test "streak factor for a four day streak" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 0, streak_days: 4)

    assert_equal 1200, points
  end

  test "streak factor for a ten day streak reaches the 1.5 cap" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 0, streak_days: 10)

    assert_equal 1500, points
  end

  test "streak factor stays capped at 1.5 for an eleven day streak" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 0, streak_days: 11)

    assert_equal 1500, points
  end

  test "streak factor stays capped at 1.5 for a thirty day streak" do
    points = ScoreCalculator.call(base_points: 1000, reference_seconds: 100, elapsed_seconds: 100, hints_used: 0, streak_days: 30)

    assert_equal 1500, points
  end

  test "enforces the 10 point minimum when the factors would otherwise score lower" do
    points = ScoreCalculator.call(base_points: 20, reference_seconds: 100, elapsed_seconds: 100, hints_used: 4, streak_days: 0)

    assert_equal 10, points
  end

  test "the multiplier applies on top of the 10 point minimum instead of the raw score" do
    points = ScoreCalculator.call(base_points: 20, reference_seconds: 100, elapsed_seconds: 100, hints_used: 4, streak_days: 0, multiplier: 2)

    assert_equal 20, points
  end

  test "the result is always an Integer" do
    points = ScoreCalculator.call(base_points: 200, reference_seconds: 180, elapsed_seconds: 240, hints_used: 1, streak_days: 4)

    assert_kind_of Integer, points
  end
end
