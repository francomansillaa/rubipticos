module Admin
  module UsersHelper
    def role_options
      User.roles.keys.map { |value| [ t("users.roles.#{value}"), value ] }
    end

    def user_status_options
      active_options("admin.users.index.statuses")
    end
  end
end
