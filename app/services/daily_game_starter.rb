class DailyGameStarter
  include GameStarterSupport

  def self.call(player:)
    new(player: player).call
  end

  def initialize(player:)
    @player = player
  end

  def call
    resumed_open_game_result || start_daily_game
  end

  private
    attr_reader :player

    def start_daily_game
      cryptic = DailyCrypticPicker.call
      return failure_result(:no_daily_cryptic) unless cryptic
      return failure_result(:already_played_daily) if player.played?(cryptic)

      begin
        success_result(player.games.create!(cryptic: cryptic, status: :pending, daily: true))
      rescue ActiveRecord::RecordNotUnique
        duplicate_daily_game_result
      rescue ActiveRecord::RecordInvalid => e
        raise unless e.record.errors.of_kind?(:base, :open_game_already_exists)

        duplicate_daily_game_result
      end
    end

    def duplicate_daily_game_result
      open_game = player.open_game
      return resumed_result(open_game) if open_game

      failure_result(:already_played_daily)
    end
end
