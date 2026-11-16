require "test_helper"

module Admin
  class StatisticsHelperTest < ActionView::TestCase
    test "the default options use the shared palette and put the legend at the bottom" do
      options = chart_options

      assert_equal Admin::StatisticsHelper::CHART_COLORS, options[:colors]
      assert_equal "bottom", options[:legend]
      assert_equal({ maintainAspectRatio: false }, options[:library])
    end

    test "the overrides win over the defaults" do
      options = chart_options(legend: false, min: 0, max: 100, suffix: "%")

      assert_equal false, options[:legend]
      assert_equal 0, options[:min]
      assert_equal 100, options[:max]
      assert_equal "%", options[:suffix]
      assert_equal Admin::StatisticsHelper::CHART_COLORS, options[:colors]
    end

    test "the chart height grows with the number of rows" do
      assert_equal "200px", chart_height(0)
      assert_equal "200px", chart_height(6)
      assert_equal "320px", chart_height(10)
    end
  end
end
