class CartsController < ApplicationController            # [ЗГЕНЕРОВАНО] rails g controller Carts show
  # ---- власний код ----
  def show; end

  def add
    variant = Variant.find(params[:variant_id])
    return redirect_back_or_to(cart_path, alert: "Немає в наявності") if variant.stock <= 0

    qty = [params[:quantity].to_i, 1].max
    cart[variant.id.to_s] = [cart[variant.id.to_s].to_i + qty, variant.stock].min   # FR-024
    redirect_back_or_to cart_path, notice: "Товар додано до кошика"
  end

  def update_item
    variant = Variant.find(params[:variant_id])
    qty = params[:quantity].to_i
    if qty <= 0
      cart.delete(variant.id.to_s)
    else
      cart[variant.id.to_s] = [qty, variant.stock].min
    end
    redirect_to cart_path
  end

  def remove_item
    cart.delete(params[:variant_id].to_s)
    redirect_to cart_path, notice: "Позицію видалено"
  end

  def clear
    session[:cart] = {}
    redirect_to cart_path, notice: "Кошик очищено"
  end
end
