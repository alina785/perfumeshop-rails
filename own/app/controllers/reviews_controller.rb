class ReviewsController < ApplicationController         # [ЗГЕНЕРОВАНО] rails g controller Reviews create
  # ---- власний код ----
  before_action :require_login

  def create
    product = Product.find(params[:product_id])
    purchased = OrderItem.joins(:order)
                         .where(orders: { user_id: current_user.id, status: "completed" }, product_id: product.id).exists?
    return redirect_to(product, alert: "Відгук можна залишити лише на куплений товар") unless purchased

    review = product.reviews.new(review_params.merge(user: current_user))
    if review.save
      redirect_to product, notice: "Дякуємо! Відгук з'явиться після модерації"
    else
      redirect_to product, alert: review.errors.full_messages.to_sentence
    end
  end

  private

  def review_params = params.require(:review).permit(:rating, :body)     # Strong Parameters
end
