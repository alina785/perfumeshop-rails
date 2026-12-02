class HomeController < ApplicationController             # [ЗГЕНЕРОВАНО] rails g controller Home index
  # ---- власний код ----
  def index
    @new_products = Product.active.includes(:brand, :variants, :reviews).newest.limit(8)
    popular_ids = OrderItem.group(:product_id).order(Arel.sql("SUM(quantity) DESC")).limit(4).pluck(:product_id)
    @popular = Product.active.includes(:brand, :variants, :reviews).where(id: popular_ids)
                      .sort_by { |p| popular_ids.index(p.id) }
    @popular = @new_products.first(4) if @popular.empty?
    @featured = Product.active.includes(:brand, :variants, :reviews).find_by(name: "Angels' Share") || @new_products.first
    @brands = Brand.order(:name)
  end
end
