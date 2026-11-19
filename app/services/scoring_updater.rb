class ScoringUpdater
  attr_reader :cryptic_type_scores, :difficulty_settings

  def initialize(scores_attributes = {}, difficulties_attributes = {})
    @cryptic_type_scores = assign(CrypticTypeScore.order(:id), scores_attributes)
    @difficulty_settings = assign(DifficultySetting.order(:id), difficulties_attributes)
  end

  def save
    records = cryptic_type_scores + difficulty_settings
    return false unless records.map(&:valid?).all?

    ApplicationRecord.transaction { records.each(&:save!) }
    true
  end

  private
    def assign(relation, attributes_by_id)
      relation.map do |record|
        record.assign_attributes(attributes_by_id.fetch(record.id.to_s, {}))
        record
      end
    end
end
