class Game < ApplicationRecord
  OPEN_STATUSES = %w[pending in_progress].freeze
  MAX_HINTS = 4

  belongs_to :player
  belongs_to :cryptic
  has_many :attempts, dependent: :destroy

  enum :status, %w[pending in_progress solved surrendered].index_by(&:itself), validate: true

  scope :open, -> { where(status: OPEN_STATUSES) }

  validate :single_open_game_per_player, if: -> { OPEN_STATUSES.include?(status) }

  def start!
    with_lock do
      return false unless pending?

      update!(status: :in_progress, started_at: Time.current)
    end
  end

  def solve!
    GameSolver.call(game: self)
  end

  def surrender!
    finish!(:surrendered, points: 0)
  end

  def finished?
    solved? || surrendered?
  end

  def elapsed_seconds
    return nil unless started_at

    ((finished_at || Time.current) - started_at).round
  end

  def request_hint!
    with_lock do
      return false unless in_progress? && hints_used < MAX_HINTS

      update!(hints_used: hints_used + 1)
    end
  end

  private
    def finish!(status, **attributes)
      with_lock do
        return false unless in_progress?

        update!(attributes.merge(status: status, finished_at: Time.current))
      end
    end

    def single_open_game_per_player
      scope = Game.open.where(player_id: player_id)
      scope = scope.where.not(id: id) if persisted?

      errors.add(:base, :open_game_already_exists) if scope.exists?
    end
end
