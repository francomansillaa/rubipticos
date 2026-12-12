class Player < ApplicationRecord
  include NameKeyed
  include LikeSearchable

  has_secure_token

  has_many :games, dependent: :restrict_with_exception

  attr_accessor :ranking_points
  attr_writer :name_blocked

  STATUSES = %w[ visible hidden blocked ].freeze
  NAME_LENGTH = (3..20).freeze

  scope :name_matching, ->(term) {
    next all if term.blank?

    where_like(:name_key, name_key_for(term))
  }
  scope :with_status, ->(status) {
    next all unless STATUSES.include?(status.to_s)

    case status.to_s
    when "visible"
      where(blocked: false)
    when "hidden"
      where(blocked: true).where.not(name_key: BlockedName.select(:name_key))
    when "blocked"
      where(blocked: true).where(name_key: BlockedName.select(:name_key))
    end
  }
  scope :filtered_by, ->(filters) {
    filters ||= {}
    name_matching(filters[:name]).with_status(filters[:status])
  }

  validates :name, presence: true, length: { in: NAME_LENGTH }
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

  def status
    return "visible" unless blocked?

    name_blocked? ? "blocked" : "hidden"
  end

  def name_blocked?
    return @name_blocked unless @name_blocked.nil?

    BlockedName.taken?(name)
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
