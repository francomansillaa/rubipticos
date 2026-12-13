class Cryptic < ApplicationRecord
  CRYPTIC_TYPES = %w[
    anagrama oculta charada contenedor inversion supresion homofono
    doble_definicion iniciales finales sustitucion simbolos combinada
  ].freeze

  DIFFICULTIES = %w[facil medio avanzado].freeze

  TEXTUAL_LIST_ATTRIBUTES = %i[definitions indicators material].freeze

  RANSACKABLE_ATTRIBUTES = %w[ difficulty cryptic_type active author ].freeze

  enum :cryptic_type, CRYPTIC_TYPES.index_by(&:itself), validate: { allow_nil: true }
  enum :difficulty, DIFFICULTIES.index_by(&:itself), validate: { allow_nil: true }

  has_many :games, dependent: :restrict_with_exception

  scope :active, -> { where(active: true) }
  scope :not_daily_eligible, -> { where(daily_eligible: false) }

  validates :source_id, presence: true, uniqueness: true
  validates :statement, presence: true
  validates :enumeration, presence: true
  validates :answer, presence: true
  validates :cryptic_type, presence: true
  validates :difficulty, presence: true

  validate :validate_enumeration_matches_answer_length
  validate :validate_textual_list_attributes
  validate :validate_double_definition_count

  validates_with HiddenAnswerValidator, if: :oculta?
  validates_with AnagramValidator, if: :anagrama?
  validates_with InitialsValidator, if: :iniciales?
  validates_with FinalsValidator, if: :finales?

  def self.ransackable_attributes(auth_object = nil)
    RANSACKABLE_ATTRIBUTES
  end

  def self.unplayed_by(player)
    where.not(id: player.games.select(:cryptic_id))
  end

  def self.authors
    where.not(author: [ nil, "" ]).distinct.order(:author).pluck(:author)
  end

  private
    def validate_enumeration_matches_answer_length
      return if enumeration.blank? || answer.blank?

      lengths = enumeration.scan(/\d+/).map(&:to_i)
      if lengths.empty?
        errors.add(:enumeration, :no_digits)
        return
      end

      errors.add(:enumeration, :length_mismatch) unless lengths.sum == AnswerNormalizer.call(answer).length
    end

    def validate_textual_list_attributes
      TEXTUAL_LIST_ATTRIBUTES.each do |attribute|
        values = public_send(attribute)

        unless values.is_a?(Array)
          errors.add(attribute, :not_an_array)
          next
        end

        next if statement.blank?

        errors.add(attribute, :not_in_statement) if values.any? { |value| !statement.include?(value.to_s) }
      end
    end

    def validate_double_definition_count
      return unless cryptic_type == "doble_definicion"
      return unless definitions.is_a?(Array)

      errors.add(:definitions, :wrong_count_for_double_definition) unless definitions.size == 2
    end
end
