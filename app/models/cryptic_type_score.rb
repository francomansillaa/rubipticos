class CrypticTypeScore < ApplicationRecord
  enum :cryptic_type, Cryptic.cryptic_types, validate: { allow_nil: true }

  validates :cryptic_type, presence: true, uniqueness: true
  validates :points, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 10, less_than_or_equal_to: 1000 }
end
