class Player < ApplicationRecord
  include NameKeyed

  has_secure_token

  has_many :games, dependent: :restrict_with_exception

  validates :name, presence: true, length: { minimum: 3, maximum: 20 }
  validate :name_without_edge_spaces, if: :will_save_change_to_name?
  validate :name_not_blocked, if: :will_save_change_to_name?

  def active_streak(on: Date.current)
    return 0 unless [ on, on - 1.day ].include?(last_played_on)

    current_streak
  end

  def open_game
    games.open.first
  end

  def played?(cryptic)
    games.exists?(cryptic_id: cryptic.id)
  end

  private
    def name_without_edge_spaces
      return if name.blank?

      errors.add(:name, :no_edge_spaces) if name != name.strip
    end

    def name_not_blocked
      return if name.blank?

      errors.add(:name, :blocked) if BlockedName.taken?(name)
    end
end
