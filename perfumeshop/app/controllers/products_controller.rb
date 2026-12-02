class ProductsController < ApplicationController         # [ЗГЕНЕРОВАНО] rails g controller Products index show
  # ---- власний код ----
  PER_PAGE = 12                                           # FR-015

  def index
    scope = Product.active.includes(:brand, :variants, :reviews)
    scope = scope.where(brand_id: params[:brand_id]) if params[:brand_id].present?
    scope = scope.where(gender: Array(params[:gender])) if params[:gender].present?
    scope = scope.where(kind: params[:kind]) if params[:kind].present?
    scope = scope.where(family: params[:family]) if params[:family].present?
    scope = scope.where(id: Variant.where(volume: params[:volume]).select(:product_id)) if params[:volume].present?

    if params[:price_min].present? || params[:price_max].present?
      min = params[:price_min].presence || 0
      max = params[:price_max].presence || 1_000_000
      scope = scope.where(id: Variant.where(price: min.to_f..max.to_f).select(:product_id))
    end
    scope = scope.where(id: Variant.where("stock > 0").select(:product_id)) if params[:in_stock] == "1"

    products = scope.to_a
    if params[:q].present?                                # пошук без урахування регістру (FR-016)
      q = params[:q].to_s.strip.downcase
      products = products.select { |p| "#{p.brand.name} #{p.name}".downcase.include?(q) }
    end
    products = sort_products(products)

    @total  = products.size
    @pages  = [(@total / PER_PAGE.to_f).ceil, 1].max
    @page   = [[params[:page].to_i, 1].max, @pages].min
    @products = products.slice((@page - 1) * PER_PAGE, PER_PAGE) || []

    @brands  = Brand.order(:name)
    @volumes = Variant.distinct.order(:volume).pluck(:volume)
  end

  def show
    @product = Product.active.includes(:brand, :variants).find(params[:id])
    @reviews = @product.reviews.where(approved: true).includes(:user).order(created_at: :desc)
    @similar = @product.similar
    @can_review = logged_in? && purchased?(@product) && !@product.reviews.exists?(user_id: current_user.id)
  end

  private

  def sort_products(products)                             # FR-018
    case params[:sort]
    when "price_asc"  then products.sort_by { |p| p.min_price || 0 }
    when "price_desc" then products.sort_by { |p| -(p.min_price || 0) }
    when "rating"     then products.sort_by { |p| -(p.average_rating || 0) }
    else                   products.sort_by { |p| -p.created_at.to_i }
    end
  end

  # Відгук можна залишити лише на куплений товар (FR-046)
  def purchased?(product)
    OrderItem.joins(:order)
             .where(orders: { user_id: current_user.id, status: "completed" }, product_id: product.id).exists?
  end
end
