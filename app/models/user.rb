class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  enum :role, { admin: 0, score_editor: 1 }, validate: { allow_nil: true }

  STATUSES = { "active" => true, "inactive" => false }.freeze

  scope :active, -> { where(active: true) }
  scope :with_role, ->(role) { roles.key?(role.to_s) ? where(role: role) : all }
  scope :active_status, ->(status) { STATUSES.key?(status.to_s) ? where(active: STATUSES[status.to_s]) : all }
  scope :email_matching, ->(email) {
    next all if email.blank?

    where("email_address LIKE ? ESCAPE '\\'", "%#{sanitize_sql_like(email.to_s.downcase)}%")
  }
  scope :filtered_by, ->(filters) {
    filters ||= {}
    with_role(filters[:role]).active_status(filters[:active]).email_matching(filters[:email])
  }

  validates :email_address, presence: true, uniqueness: true
  validates :password, length: { minimum: 8 }, allow_nil: true
  validates :role, presence: true
  validate :cannot_remove_last_active_admin, on: :update

  def deactivate
    transaction do
      return false unless update(active: false)

      sessions.destroy_all
      true
    end
  end

  def activate
    update(active: true)
  end

  private
    def cannot_remove_last_active_admin
      return unless role_in_database == "admin" && active_in_database
      return if admin? && active?

      other_active_admins = User.admin.active.where.not(id: id).exists?
      errors.add(:base, :last_active_admin) unless other_active_admins
    end
end
