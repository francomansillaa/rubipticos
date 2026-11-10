class InitialsValidator < CrypticTypeValidator
  def validate(record)
    answer = normalized_answer(record)
    return if answer.blank?

    letters = material_words(record).map { |word| word[0] }.join
    add_mismatch_error(record, :initials_mismatch) unless letters == answer
  end
end
