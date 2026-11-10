class InitialsValidator < CrypticTypeValidator
  private
    def matches?(record, answer)
      material_words(record).map { |word| word[0] }.join == answer
    end

    def error_key
      :initials_mismatch
    end
end
