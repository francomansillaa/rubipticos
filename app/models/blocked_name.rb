class BlockedName < ApplicationRecord
  include NameKeyed

  normalizes :name, with: ->(name) { name.strip }
  validates :name, presence: true
end
