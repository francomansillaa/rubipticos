class Game < ApplicationRecord
  belongs_to :player
  has_many :attempts, dependent: :destroy

  enum :status, %w[pending in_progress solved surrendered].index_by(&:itself), validate: true
end
