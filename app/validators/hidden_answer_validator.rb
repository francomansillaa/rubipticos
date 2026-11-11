class HiddenAnswerValidator < CrypticTypeValidator
  private
    def matches?(record, answer)
      normalized_material(record).include?(answer)
    end

    def error_key
      :hidden_answer_mismatch
    end
end
