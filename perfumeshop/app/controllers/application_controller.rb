class ApplicationController < ActionController::Base     # [ЗГЕНЕРОВАНО] базовий клас контролерів
  # ---- власний код: спільна логіка (сесії, автентифікація, кошик) ----
  helper_method :current_user, :logged_in?, :cart_lines, :cart_count, :cart_subtotal, :favorite_ids

  private

  # --- автентифікація: користувач зберігається в сесії ---
  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in? = current_user.present?

  def require_login
    return if logged_in?
    redirect_to login_path, alert: "Увійдіть, щоб продовжити"
  end

  # --- авторизація за ролями (FR-014, FR-054) ---
  def require_staff
    return redirect_to(login_path, alert: "Увійдіть, щоб продовжити") unless logged_in?
    forbidden unless current_user.staff?
  end

  def require_admin
    return redirect_to(login_path, alert: "Увійдіть, щоб продовжити") unless logged_in?
    forbidden unless current_user.admin?
  end

  def forbidden
    render plain: "403 — Доступ заборонено", status: :forbidden
  end

  # --- кошик у сесії: { "id варіанта" => кількість } (FR-025) ---
  def cart
    session[:cart] ||= {}
  end

  def cart_lines
    @cart_lines ||= begin
      variants = Variant.includes(product: :brand).where(id: cart.keys).index_by { |v| v.id.to_s }
      cart.filter_map { |id, qty| variants[id] && [variants[id], qty.to_i] }
    end
  end

  def cart_count    = cart.values.sum(&:to_i)
  def cart_subtotal = cart_lines.sum { |variant, qty| variant.price * qty }

  def favorite_ids
    @favorite_ids ||= logged_in? ? current_user.favorites.pluck(:product_id) : []
  end
end
