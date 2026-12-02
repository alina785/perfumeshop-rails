class SessionsController < ApplicationController         # [ЗГЕНЕРОВАНО] rails g controller Sessions new
  # ---- власний код ----
  def new; end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password])
      saved_cart = session[:cart]
      reset_session                                       # захист від фіксації сесії
      session[:cart] = saved_cart if saved_cart
      session[:user_id] = user.id
      target = user.staff? ? admin_root_path : root_path
      redirect_to target, notice: "Ви увійшли як #{user.full_name}"
    else
      flash.now[:alert] = "Невірний email або пароль"     # FR-009
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "Ви вийшли з облікового запису"
  end
end
