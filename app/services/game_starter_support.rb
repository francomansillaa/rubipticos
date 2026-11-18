module GameStarterSupport
  extend ActiveSupport::Concern

  Result = Struct.new(:success?, :game, :error, :resumed, keyword_init: true)

  private
    def resumed_open_game_result
      open_game = player.open_game
      resumed_result(open_game) if open_game
    end

    def success_result(game)
      Result.new(success?: true, game: game, error: nil, resumed: false)
    end

    def resumed_result(game)
      Result.new(success?: true, game: game, error: nil, resumed: true)
    end

    def failure_result(error)
      Result.new(success?: false, game: nil, error: error, resumed: false)
    end
end
