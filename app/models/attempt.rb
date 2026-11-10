class Attempt < ApplicationRecord
  MAX_ATTEMPTS = 5

  belongs_to :game, counter_cache: true

  before_validation :strip_guess

  validate :validate_guess_present_after_normalization

  private
    def strip_guess
      self.guess = guess.to_s.strip
    end

    def validate_guess_present_after_normalization
      errors.add(:guess, :blank) if AnswerNormalizer.call(guess).blank?
    end
end
