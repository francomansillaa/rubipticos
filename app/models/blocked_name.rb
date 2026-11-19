class BlockedName < ApplicationRecord
  include NameKeyed

  Result = Struct.new(:record, :already_blocked, keyword_init: true) do
    def blocked?
      record.persisted?
    end

    def already_blocked?
      already_blocked
    end
  end

  normalizes :name, with: ->(name) { name.strip }
  validates :name, presence: true

  def self.block!(raw_name)
    cleaned_name = raw_name.to_s.strip
    record = cleaned_name.present? ? find_or_initialize_by(name_key: name_key_for(cleaned_name)) : new
    already_blocked = record.persisted?
    record.name = cleaned_name unless already_blocked

    transaction do
      if record.save
        Player.where(name_key: record.name_key).update_all(blocked: true)
      end
    end

    Result.new(record: record, already_blocked: already_blocked)
  end
end
