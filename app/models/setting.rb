class Setting < ApplicationRecord
  SOURCE_URL_FORMAT = /\A#{URI::DEFAULT_PARSER.make_regexp(%w[http https])}\z/

  validates :source_url, format: { with: SOURCE_URL_FORMAT }, allow_blank: true

  def self.current
    first_or_initialize
  end
end
