class AttemptSubmitter
  Result = Struct.new(:success?, :game, :attempt, :error, :correct, :remaining_attempts, keyword_init: true)

  def self.call(game:, guess:)
    new(game: game, guess: guess).call
  end

  def initialize(game:, guess:)
    @game = game
    @guess = guess
  end

  def call
    game.with_lock do
      return not_in_progress_result unless game.in_progress?

      attempt = game.attempts.build(guess: guess)
      return invalid_guess_result(attempt) unless attempt.valid?

      attempt.correct = answer_matches?(attempt.guess)
      attempt.save!
      game.reload

      if attempt.correct
        GameSolver.call(game: game)
      elsif game.attempts_count >= Attempt::MAX_ATTEMPTS
        game.surrender!
      end

      success_result(attempt)
    end
  end

  private
    attr_reader :game, :guess

    def answer_matches?(guess)
      AnswerNormalizer.call(guess) == AnswerNormalizer.call(game.cryptic.answer)
    end

    def success_result(attempt)
      remaining = attempt.correct ? nil : Attempt::MAX_ATTEMPTS - game.attempts_count

      Result.new(success?: true, game: game, attempt: attempt, error: nil,
                 correct: attempt.correct, remaining_attempts: remaining)
    end

    def not_in_progress_result
      Result.new(success?: false, game: game, attempt: nil, error: :not_in_progress,
                 correct: nil, remaining_attempts: nil)
    end

    def invalid_guess_result(attempt)
      Result.new(success?: false, game: game, attempt: attempt, error: :invalid_guess,
                 correct: nil, remaining_attempts: nil)
    end
end
