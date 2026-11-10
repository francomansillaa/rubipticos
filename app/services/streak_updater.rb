class StreakUpdater
  def self.call(player:, on: Date.current)
    new(player: player, on: on).call
  end

  def initialize(player:, on:)
    @player = player
    @on = on
  end

  def call
    player.with_lock do
      next player.current_streak if player.last_played_on == on

      new_streak = consecutive? ? player.current_streak + 1 : 1
      player.update!(
        current_streak: new_streak,
        best_streak: [ player.best_streak, new_streak ].max,
        last_played_on: on
      )
      new_streak
    end
  end

  private
    attr_reader :player, :on

    def consecutive?
      player.last_played_on == on - 1.day
    end
end
