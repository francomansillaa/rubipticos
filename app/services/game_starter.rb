class GameStarter
  include GameStarterSupport

  MAX_RETRIES = 3

  def self.call(player:, difficulty:)
    new(player: player, difficulty: difficulty).call
  end

  def initialize(player:, difficulty:)
    @player = player
    @difficulty = difficulty
  end

  def call
    resumed_open_game_result || start_for_difficulty
  end

  private
    attr_reader :player, :difficulty

    def start_for_difficulty
      return failure_result(:invalid_difficulty) unless Cryptic::DIFFICULTIES.include?(difficulty)

      start_game
    end

    def start_game
      retries = 0

      loop do
        cryptic_id = available_cryptic_ids.sample
        return failure_result(:no_cryptics_available) unless cryptic_id

        begin
          game = player.games.create!(cryptic_id: cryptic_id, status: :pending)
          return success_result(game)
        rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid => e
          open_game = player.open_game
          return resumed_result(open_game) if open_game
          raise if e.is_a?(ActiveRecord::RecordInvalid)

          retries += 1
          return failure_result(:no_cryptics_available) if retries >= MAX_RETRIES
        end
      end
    end

    def available_cryptic_ids
      scope = Cryptic.active.where(difficulty: difficulty).unplayed_by(player)
      scope = scope.where.not(id: daily_cryptic.id) if daily_cryptic
      scope.pluck(:id)
    end

    def daily_cryptic
      @daily_cryptic ||= DailyCrypticPicker.call
    end
end
