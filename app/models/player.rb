class Player < ApplicationRecord
  has_secure_token

  has_many :games, dependent: :restrict_with_exception

  before_validation :strip_name

  validates :name, presence: true, length: { minimum: 3, maximum: 20 }, uniqueness: { case_sensitive: false }

  def active_streak(on: Date.current)
    return 0 unless [ on, on - 1.day ].include?(last_played_on)

    current_streak
  end

  def open_game
    games.open.first
  end

  private
    def strip_name
      self.name = name.strip if name
    end
end
