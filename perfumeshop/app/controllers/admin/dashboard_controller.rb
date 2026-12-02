class Admin::DashboardController < Admin::BaseController # [ЗГЕНЕРОВАНО] rails g controller Admin::Dashboard index
  # ---- власний код ----
  def index
    @counts = Order.group(:status).count
    @pending_reviews = Review.where(approved: false).count
    @products_count = Product.active.count
    @new_messages = ContactMessage.where(handled: false).count
    return unless current_user.admin?                     # статистика — лише адміністратору (FR-051)

    paid = Order.where.not(status: "cancelled")
    @orders_total = paid.count
    @revenue = paid.sum(:total)
    @top_items = OrderItem.joins(:order).where.not(orders: { status: "cancelled" })
                          .group(:product_name).order(Arel.sql("SUM(quantity) DESC")).limit(5).sum(:quantity)
  end
end
