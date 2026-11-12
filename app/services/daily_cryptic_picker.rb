class DailyCrypticPicker
  def self.call(date: Date.current)
    new(date: date).call
  end

  def initialize(date:)
    @date = date
  end

  def call
    return nil if eligible_cryptics.empty?

    eligible_cryptics[date.jd % eligible_cryptics.size]
  end

  private
    attr_reader :date

    def eligible_cryptics
      @eligible_cryptics ||= Cryptic.active.where(daily_eligible: true).order(:id).to_a
    end
end
