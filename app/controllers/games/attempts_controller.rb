class Games::AttemptsController < ApplicationController
  include RequirePlayer
  include OwnedGameLookup

  def create
    game = find_owned_game(params[:game_id])
    result = AttemptSubmitter.call(game: game, guess: attempt_params[:guess])

    unless result.success?
      return redirect_to game, alert: error_message(result)
    end

    redirect_to game, notice: notice_message(result)
  end

  private
    def attempt_params
      params.fetch(:attempt, {}).permit(:guess)
    end

    def error_message(result)
      return result.attempt.errors.full_messages.to_sentence if result.error == :blank_guess

      t("games.attempts.create.errors.#{result.error}")
    end

    def notice_message(result)
      return t("games.attempts.create.correct") if result.correct
      return t("games.attempts.create.surrendered") if result.game.surrendered?

      t("games.attempts.create.incorrect", count: result.remaining_attempts)
    end
end
