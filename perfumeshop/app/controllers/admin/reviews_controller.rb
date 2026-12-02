class Admin::ReviewsController < Admin::BaseController   # [ЗГЕНЕРОВАНО] rails g controller Admin::Reviews index
  # ---- власний код: модерація відгуків (FR-047) ----
  def index
    @reviews = Review.includes(:user, :product).order(:approved, created_at: :desc)
  end

  def update
    Review.find(params[:id]).update!(approved: true)
    redirect_to admin_reviews_path, notice: "Відгук опубліковано"
  end

  def destroy
    Review.find(params[:id]).destroy
    redirect_to admin_reviews_path, notice: "Відгук видалено"
  end
end
