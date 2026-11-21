class Setting < ApplicationRecord
  SOURCE_URL_FORMAT = /\A#{URI::DEFAULT_PARSER.make_regexp(%w[http https])}\z/

  attribute :source_url, :string, default: ""

  validates :source_url, format: { with: SOURCE_URL_FORMAT }, allow_blank: true

  def self.current
    first_or_initialize
  end

  def self.leaderboard_reset_at
    first&.leaderboard_reset_at
  end

  def self.reset_leaderboard!
    current.update!(leaderboard_reset_at: Time.current)
  end
end
