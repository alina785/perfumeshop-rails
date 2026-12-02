class UsersController < ApplicationController            # [ЗГЕНЕРОВАНО] rails g controller Users new
  # ---- власний код: реєстрація ----
  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)                         # роль не приймається з форми (NFR-S6)
    if @user.save
      saved_cart = session[:cart]
      reset_session
      session[:cart] = saved_cart if saved_cart           # FR-006: гостьовий кошик переноситься
      session[:user_id] = @user.id
      redirect_to root_path, notice: "Ласкаво просимо, #{@user.first_name}!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:first_name, :last_name, :email, :phone, :password, :password_confirmation)
  end
end
