class CrypticTypeValidator < ActiveModel::Validator
  private
    def normalized_answer(record)
      AnswerNormalizer.call(record.answer)
    end

    def normalized_material(record)
      AnswerNormalizer.call(material_values(record).join(" "))
    end

    def material_words(record)
      material_values(record)
        .flat_map { |value| value.to_s.split(" ") }
        .map { |word| AnswerNormalizer.call(word) }
        .reject(&:blank?)
    end

    def material_values(record)
      record.material.is_a?(Array) ? record.material : []
    end

    def add_mismatch_error(record, key)
      record.errors.add(:material, key)
    end
end
