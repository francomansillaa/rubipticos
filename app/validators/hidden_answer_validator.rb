class HiddenAnswerValidator < CrypticTypeValidator
  def validate(record)
    answer = normalized_answer(record)
    return if answer.blank?

    add_mismatch_error(record, :hidden_answer_mismatch) unless normalized_material(record).include?(answer)
  end
end
