class CrypticsQuery
  STATUSES = { "active" => true, "inactive" => false }.freeze

  def self.call(...)
    new(...).call
  end

  def self.authors
    Cryptic.where.not(author: [ nil, "" ]).distinct.order(:author).pluck(:author)
  end

  def initialize(difficulty: nil, cryptic_type: nil, status: nil, author: nil)
    @difficulty = difficulty.to_s
    @cryptic_type = cryptic_type.to_s
    @status = status.to_s
    @author = author.to_s
  end

  def call
    scope = Cryptic.order(:source_id)
    scope = scope.where(difficulty: difficulty) if Cryptic::DIFFICULTIES.include?(difficulty)
    scope = scope.where(cryptic_type: cryptic_type) if Cryptic::CRYPTIC_TYPES.include?(cryptic_type)
    scope = scope.where(active: STATUSES[status]) if STATUSES.key?(status)
    scope = scope.where(author: author) if author.present?
    scope
  end

  private
    attr_reader :difficulty, :cryptic_type, :status, :author
end
