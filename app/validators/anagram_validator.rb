class AnagramValidator < CrypticTypeValidator
  private
    def matches?(record, answer)
      normalized_material(record).chars.sort == answer.chars.sort
    end

    def error_key
      :anagram_mismatch
    end
end
