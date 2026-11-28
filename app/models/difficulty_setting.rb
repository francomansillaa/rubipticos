class DifficultySetting < ApplicationRecord
  enum :difficulty, Cryptic.difficulties, validate: { allow_nil: true }

  validates :difficulty, presence: true, uniqueness: true
  validates :multiplier, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 5 }
  validates :reference_seconds, presence: true, numericality: { only_integer: true, greater_than: 0 }

  def self.indexed_by_difficulty
    all.index_by(&:difficulty)
  end
end
