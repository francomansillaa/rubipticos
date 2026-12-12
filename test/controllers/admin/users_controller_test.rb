require "test_helper"

module Admin
  class UsersControllerTest < ActionDispatch::IntegrationTest
    setup do
      @admin = User.create!(email_address: "admin_be4@example.com", password: "password123", role: :admin)
      @editor = User.create!(email_address: "editor_be4@example.com", password: "password123", role: :score_editor)
    end

    test "unauthenticated visitor is redirected to login" do
      get admin_users_path
      assert_redirected_to new_session_path

      post admin_users_path, params: { user: { email_address: "nuevo@example.com", password: "password123", password_confirmation: "password123", role: "score_editor" } }
      assert_redirected_to new_session_path
    end

    test "score_editor cannot access user management" do
      sign_in_as(@editor)

      get admin_users_path
      assert_redirected_to admin_scoring_path
      assert_equal I18n.t("admin.authorization.forbidden"), flash[:alert]

      get new_admin_user_path
      assert_redirected_to admin_scoring_path

      assert_no_difference "User.count" do
        post admin_users_path, params: { user: { email_address: "bloqueado@example.com", password: "password123", password_confirmation: "password123", role: "score_editor" } }
      end
      assert_redirected_to admin_scoring_path

      patch admin_user_path(@editor), params: { user: { role: "admin" } }
      assert_redirected_to admin_scoring_path
      assert @editor.reload.score_editor?

      patch deactivate_admin_user_path(@editor)
      assert @editor.reload.active?
      assert_redirected_to admin_scoring_path
    end

    test "admin can view users list" do
      sign_in_as(@admin)

      get admin_users_path
      assert_response :success
      assert_includes response.body, @admin.email_address
      assert_includes response.body, @editor.email_address
    end

    test "admin can create a new user with a role" do
      sign_in_as(@admin)

      get new_admin_user_path
      assert_response :success

      assert_difference "User.count", 1 do
        post admin_users_path, params: {
          user: {
            email_address: "nuevo_editor@example.com",
            password: "password123",
            password_confirmation: "password123",
            role: "score_editor"
          }
        }
      end

      assert_redirected_to admin_users_path
      created = User.find_by!(email_address: "nuevo_editor@example.com")
      assert created.score_editor?
      assert created.active?
    end

    test "admin gets unprocessable entity when creating an invalid user" do
      sign_in_as(@admin)

      assert_no_difference "User.count" do
        post admin_users_path, params: {
          user: {
            email_address: "",
            password: "password123",
            password_confirmation: "password123",
            role: "score_editor"
          }
        }
      end
      assert_response :unprocessable_entity

      assert_no_difference "User.count" do
        post admin_users_path, params: {
          user: {
            email_address: @editor.email_address,
            password: "password123",
            password_confirmation: "password123",
            role: "score_editor"
          }
        }
      end
      assert_response :unprocessable_entity

      assert_no_difference "User.count" do
        post admin_users_path, params: {
          user: {
            email_address: "corta@example.com",
            password: "123",
            password_confirmation: "123",
            role: "score_editor"
          }
        }
      end
      assert_response :unprocessable_entity
    end

    test "responds with bad request when params are malformed" do
      sign_in_as(@admin)

      post admin_users_path, params: { user: [ "x" ] }
      assert_response :bad_request

      patch admin_user_path(@editor), params: { user: [ "x" ] }
      assert_response :bad_request
    end

    test "responds with not found when editing a nonexistent user" do
      sign_in_as(@admin)

      get edit_admin_user_path(id: -1)
      assert_response :not_found
    end

    test "admin can edit user email and role without changing password" do
      sign_in_as(@admin)
      original_digest = @editor.password_digest

      get edit_admin_user_path(@editor)
      assert_response :success

      patch admin_user_path(@editor), params: {
        user: {
          email_address: "editor_actualizado@example.com",
          role: "admin",
          password: "",
          password_confirmation: ""
        }
      }

      assert_redirected_to admin_users_path
      @editor.reload
      assert_equal "editor_actualizado@example.com", @editor.email_address
      assert @editor.admin?
      assert_equal original_digest, @editor.password_digest
    end

    test "admin can deactivate and reactivate another user" do
      sign_in_as(@admin)

      patch deactivate_admin_user_path(@editor)
      assert_redirected_to admin_users_path
      assert_not @editor.reload.active?

      patch activate_admin_user_path(@editor)
      assert_redirected_to admin_users_path
      assert @editor.reload.active?
    end

    test "admin cannot deactivate the last active admin" do
      User.admin.where.not(id: @admin.id).update_all(active: false)
      sign_in_as(@admin)

      patch deactivate_admin_user_path(@admin)
      assert_redirected_to admin_users_path
      assert @admin.reload.active?
      assert_includes flash[:alert], I18n.t("activerecord.errors.models.user.attributes.base.last_active_admin")
    end

    test "admin sees every user without filters" do
      sign_in_as(@admin)

      get admin_users_path

      assert_response :success
      assert_select "tbody tr", count: User.count
    end

    test "filters by role" do
      sign_in_as(@admin)

      get admin_users_path(q: { role_eq: "admin" })

      assert_select "tbody tr", count: User.admin.count
      assert_includes response.body, @admin.email_address
      assert_not_includes response.body, @editor.email_address
    end

    test "filters by status" do
      @editor.deactivate
      sign_in_as(@admin)

      get admin_users_path(q: { active_eq: "false" })

      assert_includes response.body, @editor.email_address
      assert_not_includes response.body, @admin.email_address
    end

    test "filters by email" do
      sign_in_as(@admin)

      get admin_users_path(q: { email_address_cont: "editor_be4" })

      assert_includes response.body, @editor.email_address
      assert_not_includes response.body, @admin.email_address
    end

    test "combines role, status and email filters" do
      other_admin = User.create!(email_address: "second_admin@example.com", password: "password123", role: :admin)
      sign_in_as(@admin)

      get admin_users_path(q: { role_eq: "admin", active_eq: "true", email_address_cont: "admin_be4" })

      assert_includes response.body, @admin.email_address
      assert_not_includes response.body, other_admin.email_address
      assert_not_includes response.body, @editor.email_address
    end

    test "pagination links keep the current filters" do
      15.times { |n| User.create!(email_address: "role_page_#{n}@example.com", password: "password123", role: :score_editor) }
      sign_in_as(@admin)

      get admin_users_path(q: { role_eq: "score_editor" }, per_page: "10")

      assert_select "a.page-link[href*='q%5Brole_eq%5D=score_editor'][href*='per_page=10']", minimum: 1
    end

    test "clear button only appears when filters are active" do
      sign_in_as(@admin)

      get admin_users_path
      assert_select "a", text: I18n.t("admin.shared.filters.clear"), count: 0

      get admin_users_path(q: { role_eq: "admin" })
      assert_select "a", text: I18n.t("admin.shared.filters.clear"), count: 1
    end

    test "an attribute outside the allowlist is ignored" do
      sign_in_as(@admin)

      get admin_users_path(q: { password_digest_start: "$2a$", id_eq: @admin.id })

      assert_response :success
      assert_select "tbody tr", count: User.count
    end

    test "malformed filter params do not break the listing" do
      sign_in_as(@admin)

      get admin_users_path(q: [ "x" ])
      assert_response :success
      assert_select "tbody tr", count: User.count

      get admin_users_path(q: "x")
      assert_response :success
      assert_select "tbody tr", count: User.count

      get admin_users_path(q: { role_eq: "", active_eq: "", email_address_cont: "" })
      assert_response :success
      assert_select "tbody tr", count: User.count
    end

    test "deactivated user cannot sign in" do
      @editor.deactivate

      post session_path, params: { email_address: @editor.email_address, password: "password123" }
      assert_redirected_to new_session_path
      assert_equal I18n.t("sessions.create.inactive_account"), flash[:alert]
    end

    private
      def sign_in_as(user)
        post session_path, params: { email_address: user.email_address, password: "password123" }
        assert_redirected_to(user.score_editor? ? admin_scoring_path : admin_root_path)
      end
  end
end
