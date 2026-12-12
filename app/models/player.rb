class Player < ApplicationRecord
  include NameKeyed
  include LikeSearchable

  has_secure_token

  has_many :games, dependent: :restrict_with_exception

  attr_accessor :ranking_points
  attr_writer :name_blocked

  STATUSES = %w[ visible hidden blocked ].freeze
  NAME_LENGTH = (3..20).freeze
  RANSACKABLE_SCOPES = %i[ name_matching with_status ].freeze

  validates :name, presence: true, length: { in: NAME_LENGTH }
  validate :name_without_edge_spaces, if: :will_save_change_to_name?
  validate :name_not_blocked, if: :will_save_change_to_name?

  def self.ransackable_scopes(auth_object = nil)
    RANSACKABLE_SCOPES
  end

  def self.ransackable_scopes_skip_sanitize_args
    RANSACKABLE_SCOPES
  end

  def self.name_matching(term)
    return all if term.blank?

    where_like(:name_key, name_key_for(term.to_s))
  end

  def self.with_status(status)
    case status.to_s
    when "visible" then where(blocked: false)
    when "hidden" then where(blocked: true).where.not(name_key: BlockedName.select(:name_key))
    when "blocked" then where(blocked: true).where(name_key: BlockedName.select(:name_key))
    else all
    end
  end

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
