class CrypticTypeScore < ApplicationRecord
  enum :cryptic_type, { double_definition: 0, anagram: 1, hidden: 2, initials: 3, finals: 4 }

  validates :cryptic_type, presence: true, uniqueness: true
  validates :points, presence: true, numericality: { greater_than_or_equal_to: 10, less_than_or_equal_to: 1000 }
end
