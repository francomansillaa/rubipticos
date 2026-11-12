module NameKeyed
  extend ActiveSupport::Concern

  included do
    before_validation :assign_name_key
    validate :name_key_uniqueness
  end

  class_methods do
    def taken?(name)
      return false if name.blank?

      where(name_key: name.downcase).exists?
    end
  end

  private
    def assign_name_key
      self.name_key = name.downcase if name
    end

    def name_key_uniqueness
      return if name.blank?

      scope = self.class.where(name_key: name.downcase)
      scope = scope.where.not(id: id) if persisted?
      errors.add(:name, :taken) if scope.exists?
    end
end
