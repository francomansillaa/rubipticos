class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  enum :role, { admin: 0, score_editor: 1 }, validate: { allow_nil: true }

  validates :email_address, presence: true, uniqueness: true
  validates :role, presence: true
end
