class FinalsValidator < CrypticTypeValidator
  private
    def matches?(record, answer)
      material_words(record).map { |word| word[-1] }.join == answer
    end

    def error_key
      :finals_mismatch
    end
end
