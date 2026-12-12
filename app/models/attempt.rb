class Attempt < ApplicationRecord
  MAX_ATTEMPTS = 5
  DIGITS = /\p{N}/

  belongs_to :game, counter_cache: true

  before_validation :strip_guess

  validate :validate_guess

  private
    def strip_guess
      self.guess = guess.to_s.strip
    end

    def validate_guess
      if guess.match?(DIGITS)
        errors.add(:guess, :contains_digits)
      elsif AnswerNormalizer.call(guess).blank?
        errors.add(:guess, :blank)
      end
    end
end
