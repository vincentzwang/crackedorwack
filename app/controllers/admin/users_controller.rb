class Admin::UsersController < Admin::BaseController
  def index
    redirect_to admin_root_path
  end

  def toggle_admin
    user = User.find(params[:id])
    user.update!(admin: !user.admin)
    redirect_to admin_root_path, notice: "#{user.email} admin set to #{user.admin}."
  end
end
