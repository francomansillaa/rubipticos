module Admin
  class SettingsController < BaseController
    def update
      @setting = Setting.current

      if @setting.update(setting_params)
        redirect_to admin_root_path, notice: t(".updated")
      else
        flash.now[:alert] = t(".invalid")
        render "admin/dashboard/show", status: :unprocessable_entity
      end
    end

    private
      def setting_params
        params.expect(setting: [ :source_url, :welcome_text ])
      end
  end
end
