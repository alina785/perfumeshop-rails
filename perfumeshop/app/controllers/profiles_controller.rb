class ProfilesController < ApplicationController         # [ЗГЕНЕРОВАНО] rails g controller Profiles show
  # ---- власний код: особистий кабінет ----
  before_action :require_login

  def show
    @user = current_user
  end

  def update
    @user = current_user
    attrs = profile_params
    attrs = attrs.except(:password, :password_confirmation) if attrs[:password].blank?
    if @user.update(attrs)
      redirect_to profile_path, notice: "Профіль оновлено"
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    params.require(:user).permit(:first_name, :last_name, :phone, :password, :password_confirmation)
  end
end
