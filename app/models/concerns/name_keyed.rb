module NameKeyed
  extend ActiveSupport::Concern

  included do
    normalizes :name, with: ->(name) { name.unicode_normalize(:nfc) }

    before_validation :assign_name_key
    validate :name_key_uniqueness, if: :will_save_change_to_name?
  end

  class_methods do
    def taken?(name)
      return false if name.blank?

      where(name_key: name_key_for(name)).exists?
    end

    def name_key_for(name)
      name.unicode_normalize(:nfc).downcase
    end
  end

  private
    def assign_name_key
      self.name_key = self.class.name_key_for(name) if name
    end

    def name_key_uniqueness
      return if name.blank?

      scope = self.class.where(name_key: self.class.name_key_for(name))
      scope = scope.where.not(id: id) if persisted?
      errors.add(:name, :taken) if scope.exists?
    end
end
