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
      return failure_result(:already_played_daily) if already_played?(cryptic)

      begin
        success_result(player.games.create!(cryptic: cryptic, status: :pending, daily: true))
      rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
        open_game = player.open_game
        return resumed_result(open_game) if open_game

        failure_result(:already_played_daily)
      end
    end

    def already_played?(cryptic)
      player.games.exists?(cryptic_id: cryptic.id)
    end
end
