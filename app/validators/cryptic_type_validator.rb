class CrypticTypeValidator < ActiveModel::Validator
  CONNECTOR_WORDS = %w[Y E].freeze

  def validate(record)
    answer = normalized_answer(record)
    return if answer.blank?

    add_mismatch_error(record) unless matches?(record, answer)
  end

  private
    def matches?(record, answer)
      raise NotImplementedError
    end

    def error_key
      raise NotImplementedError
    end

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
        .reject { |word| CONNECTOR_WORDS.include?(word) }
    end

    def material_values(record)
      record.material.is_a?(Array) ? record.material : []
    end

    def add_mismatch_error(record)
      record.errors.add(:material, error_key)
    end
end
