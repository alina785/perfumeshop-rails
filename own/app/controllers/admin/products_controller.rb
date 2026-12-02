class Admin::ProductsController < Admin::BaseController  # [ЗГЕНЕРОВАНО] rails g controller Admin::Products index new edit
  # ---- власний код: CRUD товарів (FR-035, FR-037) ----
  def index
    @products = Product.includes(:brand, :variants).order(:id)
  end

  def new
    @product = Product.new(gender: "female", kind: "parfum")
    build_variants
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to admin_products_path, notice: "Товар створено"
    else
      build_variants
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @product = Product.find(params[:id])
    build_variants
  end

  def update
    @product = Product.find(params[:id])
    if @product.update(product_params)
      redirect_to admin_products_path, notice: "Товар оновлено"
    else
      build_variants
      render :edit, status: :unprocessable_entity
    end
  end

  # FR-040: товар, що є в замовленнях, архівується замість видалення
  def destroy
    product = Product.find(params[:id])
    if OrderItem.exists?(product_id: product.id)
      product.update!(archived: true)
      redirect_to admin_products_path, notice: "Товар є в замовленнях, тому його архівовано"
    else
      product.destroy
      redirect_to admin_products_path, notice: "Товар видалено"
    end
  end

  private

  def build_variants
    existing = @product.variants.map(&:volume)
    [30, 50, 100].each { |volume| @product.variants.build(volume: volume) unless existing.include?(volume) }
  end

  def product_params
    params.require(:product).permit(:brand_id, :name, :description, :gender, :kind, :family,
                                    :notes_top, :notes_heart, :notes_base, :image_url, :archived,
                                    variants_attributes: [:id, :volume, :price, :stock, :_destroy])
  end
end
