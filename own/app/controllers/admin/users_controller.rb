class Admin::UsersController < Admin::BaseController     # [ЗГЕНЕРОВАНО] rails g controller Admin::Users index
  # ---- власний код: користувачі та ролі — лише адміністратор (BR-10, FR-054) ----
  before_action :require_admin

  def index
    @users = User.order(:id)
  end

  def update
    user = User.find(params[:id])
    if user == current_user
      redirect_to admin_users_path, alert: "Не можна змінити власну роль"
    elsif User::ROLES.include?(params[:role])
      user.update!(role: params[:role])
      redirect_to admin_users_path, notice: "Роль змінено"
    else
      redirect_to admin_users_path, alert: "Недопустима роль"
    end
  end
end
