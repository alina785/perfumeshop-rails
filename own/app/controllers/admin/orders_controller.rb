class Admin::OrdersController < Admin::BaseController    # [ЗГЕНЕРОВАНО] rails g controller Admin::Orders index show
  # ---- власний код: обробка замовлень (FR-038, FR-039) ----
  def index
    @orders = Order.order(created_at: :desc)
    @orders = @orders.where(status: params[:status]) if params[:status].present?
    from = (Date.parse(params[:from]) rescue nil) if params[:from].present?
    to   = (Date.parse(params[:to]) rescue nil)   if params[:to].present?
    @orders = @orders.where("created_at >= ?", from.beginning_of_day) if from
    @orders = @orders.where("created_at <= ?", to.end_of_day) if to
  end

  def show
    @order = Order.includes(:order_items).find(params[:id])
  end

  def update
    order = Order.find(params[:id])
    order.change_status!(params[:status])
    redirect_to admin_order_path(order), notice: "Статус змінено"
  rescue ArgumentError, ActiveRecord::RecordInvalid => e
    redirect_to admin_order_path(order), alert: e.message
  end
end
