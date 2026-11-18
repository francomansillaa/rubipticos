require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "valid user with default role" do
    user = User.new(email_address: "new@example.com", password: "password123")
    assert user.valid?
    assert_equal "score_editor", user.role
  end

  test "requires email_address presence" do
    user = User.new(email_address: "", password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:email_address], "no puede estar en blanco"
  end

  test "requires unique email_address" do
    user = User.new(email_address: users(:one).email_address, password: "password123")
    assert_not user.valid?
    assert_includes user.errors.attribute_names, :email_address
  end

  test "allows changing role to admin" do
    user = User.new(email_address: "admin_new@example.com", password: "password123", role: :admin)
    assert user.valid?
    assert user.admin?
  end

  test "active scope returns only active users" do
    active_user = User.create!(email_address: "activo@example.com", password: "password123", role: :score_editor, active: true)
    inactive_user = User.create!(email_address: "inactivo@example.com", password: "password123", role: :score_editor, active: false)

    assert_includes User.active, active_user
    assert_not_includes User.active, inactive_user
  end

  test "deactivate marks user inactive and destroys active sessions" do
    user = User.create!(email_address: "editor@example.com", password: "password123", role: :score_editor)
    user.sessions.create!

    assert user.deactivate
    assert_not user.reload.active?
    assert_empty user.sessions
  end

  test "cannot deactivate the last active admin" do
    User.admin.update_all(active: false)
    only_admin = User.create!(email_address: "unico_admin@example.com", password: "password123", role: :admin, active: true)

    assert_not only_admin.deactivate
    assert only_admin.reload.active?
    assert_includes only_admin.errors[:base], I18n.t("activerecord.errors.models.user.attributes.base.last_active_admin")
  end

  test "cannot demote the last active admin to score_editor" do
    User.admin.update_all(active: false)
    only_admin = User.create!(email_address: "unico_admin_rol@example.com", password: "password123", role: :admin, active: true)

    assert_not only_admin.update(role: :score_editor)
    assert only_admin.reload.admin?
    assert_includes only_admin.errors[:base], I18n.t("activerecord.errors.models.user.attributes.base.last_active_admin")
  end

  test "can deactivate an admin when another active admin exists" do
    User.admin.update_all(active: false)
    first_admin = User.create!(email_address: "admin1@example.com", password: "password123", role: :admin, active: true)
    _second_admin = User.create!(email_address: "admin2@example.com", password: "password123", role: :admin, active: true)

    assert first_admin.deactivate
    assert_not first_admin.reload.active?
  end
end
