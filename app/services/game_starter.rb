class GameStarter
  MAX_RETRIES = 3

  Result = Struct.new(:success?, :game, :error, :resumed, keyword_init: true)

  def self.call(player:, difficulty:)
    new(player: player, difficulty: difficulty).call
  end

  def initialize(player:, difficulty:)
    @player = player
    @difficulty = difficulty
  end

  def call
    open_game = player.games.open.first
    return resumed_result(open_game) if open_game

    return invalid_difficulty_result unless Cryptic::DIFFICULTIES.include?(difficulty)

    start_game
  end

  private
    attr_reader :player, :difficulty

    def start_game
      retries = 0

      loop do
        cryptic_id = available_cryptic_ids.sample
        return no_cryptics_available_result unless cryptic_id

        begin
          game = player.games.create!(cryptic_id: cryptic_id, status: :pending)
          return success_result(game)
        rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid => e
          open_game = player.games.open.first
          return resumed_result(open_game) if open_game
          raise if e.is_a?(ActiveRecord::RecordInvalid)

          retries += 1
          return no_cryptics_available_result if retries >= MAX_RETRIES
        end
      end
    end

    def available_cryptic_ids
      Cryptic.active.where(difficulty: difficulty).unplayed_by(player).pluck(:id)
    end

    def success_result(game)
      Result.new(success?: true, game: game, error: nil, resumed: false)
    end

    def resumed_result(game)
      Result.new(success?: true, game: game, error: nil, resumed: true)
    end

    def invalid_difficulty_result
      Result.new(success?: false, game: nil, error: :invalid_difficulty, resumed: false)
    end

    def no_cryptics_available_result
      Result.new(success?: false, game: nil, error: :no_cryptics_available, resumed: false)
    end
end
