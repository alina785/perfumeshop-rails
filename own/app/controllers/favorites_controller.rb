class FavoritesController < ApplicationController        # [ЗГЕНЕРОВАНО] rails g controller Favorites index
  # ---- власний код ----
  before_action :require_login

  def index
    @products = current_user.favorite_products.includes(:brand, :variants, :reviews)
  end

  def create
    current_user.favorites.find_or_create_by(product_id: params[:product_id])
    redirect_back_or_to favorites_path, notice: "Додано в обране"
  end

  # :id — це id товару
  def destroy
    current_user.favorites.find_by(product_id: params[:id])&.destroy
    redirect_back_or_to favorites_path, notice: "Видалено з обраного"
  end
end
