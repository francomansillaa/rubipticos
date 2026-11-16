class Setting < ApplicationRecord
  validates :source_url, format: { with: URI::DEFAULT_PARSER.make_regexp(%w[http https]) }, allow_blank: true

  def self.current
    first_or_initialize
  end
end
