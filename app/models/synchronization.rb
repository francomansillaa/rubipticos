class Synchronization < ApplicationRecord
  belongs_to :user

  scope :latest_first, -> { order(created_at: :desc, id: :desc) }
end
