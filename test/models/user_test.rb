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

  test "with_role filters by the given role" do
    admin = User.create!(email_address: "with_role_admin@example.com", password: "password123", role: :admin)
    editor = User.create!(email_address: "with_role_editor@example.com", password: "password123", role: :score_editor)

    assert_includes User.with_role("admin"), admin
    assert_not_includes User.with_role("admin"), editor
  end

  test "with_role returns everyone when the role is blank or invalid" do
    admin = User.create!(email_address: "with_role_blank@example.com", password: "password123", role: :admin)

    assert_includes User.with_role(""), admin
    assert_includes User.with_role(nil), admin
    assert_includes User.with_role("bogus"), admin
  end

  test "active_status filters active and inactive users" do
    active_user = User.create!(email_address: "status_active@example.com", password: "password123", role: :score_editor, active: true)
    inactive_user = User.create!(email_address: "status_inactive@example.com", password: "password123", role: :score_editor, active: false)

    assert_includes User.active_status("active"), active_user
    assert_not_includes User.active_status("active"), inactive_user

    assert_includes User.active_status("inactive"), inactive_user
    assert_not_includes User.active_status("inactive"), active_user
  end

  test "active_status returns everyone when the status is blank or invalid" do
    active_user = User.create!(email_address: "status_blank@example.com", password: "password123", role: :score_editor, active: true)
    inactive_user = User.create!(email_address: "status_blank_2@example.com", password: "password123", role: :score_editor, active: false)

    assert_includes User.active_status(""), active_user
    assert_includes User.active_status(""), inactive_user
    assert_includes User.active_status("bogus"), active_user
    assert_includes User.active_status("bogus"), inactive_user
  end

  test "email_matching is case-insensitive" do
    user = User.create!(email_address: "mixedcase@example.com", password: "password123", role: :score_editor)

    assert_includes User.email_matching("MIXEDCASE"), user
    assert_includes User.email_matching("mixedcase"), user
    assert_includes User.email_matching("MiXeDcAsE"), user
  end

  test "email_matching escapes LIKE wildcard characters" do
    user = User.create!(email_address: "wild_card@example.com", password: "password123", role: :score_editor)
    other = User.create!(email_address: "wildxcard@example.com", password: "password123", role: :score_editor)

    result = User.email_matching("wild_card")

    assert_includes result, user
    assert_not_includes result, other
  end

  test "email_matching with a percent sign only matches a literal percent" do
    user = User.create!(email_address: "has%percent@example.com", password: "password123", role: :score_editor)
    other = User.create!(email_address: "haspercent@example.com", password: "password123", role: :score_editor)

    result = User.email_matching("has%percent")

    assert_includes result, user
    assert_not_includes result, other
  end

  test "email_matching returns everyone when the email is blank" do
    user = User.create!(email_address: "blank_search@example.com", password: "password123", role: :score_editor)

    assert_includes User.email_matching(""), user
    assert_includes User.email_matching(nil), user
  end

  test "scopes combine to filter by role, status and email together" do
    match = User.create!(email_address: "combo_match@example.com", password: "password123", role: :admin, active: true)
    wrong_role = User.create!(email_address: "combo_role@example.com", password: "password123", role: :score_editor, active: true)
    wrong_status = User.create!(email_address: "combo_status@example.com", password: "password123", role: :admin, active: false)
    wrong_email = User.create!(email_address: "other@example.com", password: "password123", role: :admin, active: true)

    result = User.with_role("admin").active_status("active").email_matching("combo")

    assert_includes result, match
    assert_not_includes result, wrong_role
    assert_not_includes result, wrong_status
    assert_not_includes result, wrong_email
  end

  test "filtered_by with no filters returns everyone" do
    user = User.create!(email_address: "filtered_by_none@example.com", password: "password123", role: :admin, active: true)

    assert_includes User.filtered_by({}), user
    assert_includes User.filtered_by(nil), user
  end

  test "filtered_by filters by role" do
    admin = User.create!(email_address: "filtered_by_role_admin@example.com", password: "password123", role: :admin)
    editor = User.create!(email_address: "filtered_by_role_editor@example.com", password: "password123", role: :score_editor)

    result = User.filtered_by(role: "admin")

    assert_includes result, admin
    assert_not_includes result, editor
  end

  test "filtered_by filters by active status" do
    active_user = User.create!(email_address: "filtered_by_status_active@example.com", password: "password123", role: :score_editor, active: true)
    inactive_user = User.create!(email_address: "filtered_by_status_inactive@example.com", password: "password123", role: :score_editor, active: false)

    result = User.filtered_by(active: "inactive")

    assert_includes result, inactive_user
    assert_not_includes result, active_user
  end

  test "filtered_by filters by email" do
    user = User.create!(email_address: "filtered_by_email_match@example.com", password: "password123", role: :score_editor)
    other = User.create!(email_address: "other_unrelated@example.com", password: "password123", role: :score_editor)

    result = User.filtered_by(email: "filtered_by_email_match")

    assert_includes result, user
    assert_not_includes result, other
  end

  test "filtered_by combines role, status and email filters" do
    match = User.create!(email_address: "filtered_by_combo_match@example.com", password: "password123", role: :admin, active: true)
    wrong_role = User.create!(email_address: "filtered_by_combo_role@example.com", password: "password123", role: :score_editor, active: true)
    wrong_status = User.create!(email_address: "filtered_by_combo_status@example.com", password: "password123", role: :admin, active: false)
    wrong_email = User.create!(email_address: "filtered_by_other@example.com", password: "password123", role: :admin, active: true)

    result = User.filtered_by(role: "admin", active: "active", email: "combo")

    assert_includes result, match
    assert_not_includes result, wrong_role
    assert_not_includes result, wrong_status
    assert_not_includes result, wrong_email
  end

  test "filtered_by ignores blank or invalid filter values" do
    admin = User.create!(email_address: "filtered_by_invalid_admin@example.com", password: "password123", role: :admin, active: true)
    editor = User.create!(email_address: "filtered_by_invalid_editor@example.com", password: "password123", role: :score_editor, active: false)

    result = User.filtered_by(role: "bogus", active: "", email: nil)

    assert_includes result, admin
    assert_includes result, editor
  end
end
