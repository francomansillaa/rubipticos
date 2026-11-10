class DifficultySetting < ApplicationRecord
  enum :difficulty, { easy: 0, medium: 1, hard: 2 }

  validates :difficulty, presence: true, uniqueness: true
  validates :multiplier, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 5 }
  validates :reference_seconds, presence: true, numericality: { greater_than: 0 }
end
