class AnagramValidator < CrypticTypeValidator
  def validate(record)
    answer = normalized_answer(record)
    return if answer.blank?

    add_mismatch_error(record, :anagram_mismatch) unless normalized_material(record).chars.sort == answer.chars.sort
  end
end
