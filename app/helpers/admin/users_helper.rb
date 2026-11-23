module Admin
  module UsersHelper
    def role_options
      User.roles.keys.map { |value| [ t("users.roles.#{value}"), value ] }
    end

    def user_status_options
      User::STATUSES.keys.map { |value| [ t("admin.users.index.statuses.#{value}"), value ] }
    end
  end
end
