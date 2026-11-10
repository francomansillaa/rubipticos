class FinalsValidator < CrypticTypeValidator
  def validate(record)
    answer = normalized_answer(record)
    return if answer.blank?

    letters = material_words(record).map { |word| word[-1] }.join
    add_mismatch_error(record, :finals_mismatch) unless letters == answer
  end
end
