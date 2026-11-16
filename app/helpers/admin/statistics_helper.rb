module Admin::StatisticsHelper
  CHART_COLORS = %w[
    #0d6efd
    #198754
    #ffc107
    #dc3545
    #0dcaf0
    #6f42c1
    #fd7e14
    #20c997
    #d63384
    #6c757d
  ].freeze

  MIN_CHART_HEIGHT = 200
  CHART_ROW_HEIGHT = 32

  def chart_options(overrides = {})
    {
      colors: CHART_COLORS,
      legend: "bottom",
      library: { maintainAspectRatio: false }
    }.merge(overrides)
  end

  def chart_height(rows_count)
    "#{[ MIN_CHART_HEIGHT, rows_count * CHART_ROW_HEIGHT ].max}px"
  end
end
