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

  test "ransackable_attributes only exposes the listing filters" do
    assert_equal %w[ role active email_address ], User.ransackable_attributes
    assert_empty User.ransackable_associations
    assert_empty User.ransackable_scopes
  end

  test "ransack filters by role" do
    admin = User.create!(email_address: "ransack_role_admin@example.com", password: "password123", role: :admin)
    editor = User.create!(email_address: "ransack_role_editor@example.com", password: "password123", role: :score_editor)

    result = User.ransack(role_eq: "admin").result

    assert_includes result, admin
    assert_not_includes result, editor
  end

  test "ransack filters active and inactive users" do
    active_user = User.create!(email_address: "ransack_active@example.com", password: "password123", role: :score_editor, active: true)
    inactive_user = User.create!(email_address: "ransack_inactive@example.com", password: "password123", role: :score_editor, active: false)

    assert_includes User.ransack(active_eq: "true").result, active_user
    assert_not_includes User.ransack(active_eq: "true").result, inactive_user

    assert_includes User.ransack(active_eq: "false").result, inactive_user
    assert_not_includes User.ransack(active_eq: "false").result, active_user
  end

  test "ransack searches the email address case-insensitively" do
    user = User.create!(email_address: "mixedcase@example.com", password: "password123", role: :score_editor)

    assert_includes User.ransack(email_address_cont: "MIXEDCASE").result, user
    assert_includes User.ransack(email_address_cont: "mixedcase").result, user
    assert_includes User.ransack(email_address_cont: "MiXeDcAsE").result, user
  end

  test "ransack escapes LIKE wildcard characters in the email search" do
    user = User.create!(email_address: "wild_card@example.com", password: "password123", role: :score_editor)
    other = User.create!(email_address: "wildxcard@example.com", password: "password123", role: :score_editor)

    result = User.ransack(email_address_cont: "wild_card").result

    assert_includes result, user
    assert_not_includes result, other
  end

  test "ransack matches a literal percent sign in the email search" do
    user = User.create!(email_address: "has%percent@example.com", password: "password123", role: :score_editor)
    other = User.create!(email_address: "haspercent@example.com", password: "password123", role: :score_editor)

    result = User.ransack(email_address_cont: "has%percent").result

    assert_includes result, user
    assert_not_includes result, other
  end

  test "ransack combines role, status and email filters" do
    match = User.create!(email_address: "ransack_combo_match@example.com", password: "password123", role: :admin, active: true)
    wrong_role = User.create!(email_address: "ransack_combo_role@example.com", password: "password123", role: :score_editor, active: true)
    wrong_status = User.create!(email_address: "ransack_combo_status@example.com", password: "password123", role: :admin, active: false)
    wrong_email = User.create!(email_address: "ransack_other@example.com", password: "password123", role: :admin, active: true)

    result = User.ransack(role_eq: "admin", active_eq: "true", email_address_cont: "ransack_combo").result

    assert_includes result, match
    assert_not_includes result, wrong_role
    assert_not_includes result, wrong_status
    assert_not_includes result, wrong_email
  end

  test "ransack returns everyone when every filter is blank" do
    user = User.create!(email_address: "ransack_blank@example.com", password: "password123", role: :admin, active: true)
    other = User.create!(email_address: "ransack_blank_2@example.com", password: "password123", role: :score_editor, active: false)

    result = User.ransack(role_eq: "", active_eq: "", email_address_cont: "").result

    assert_includes result, user
    assert_includes result, other
  end

  test "ransack ignores attributes outside the allowlist" do
    user = User.create!(email_address: "ransack_not_allowed@example.com", password: "password123", role: :admin)

    assert_includes User.ransack(password_digest_start: "$2a$").result, user
    assert_includes User.ransack(id_eq: user.id + 1).result, user
  end
end
