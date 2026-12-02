class PagesController < ApplicationController            # [ЗГЕНЕРОВАНО] rails g controller Pages about
  # ---- власний код ----
  def about; end
  def delivery; end
  def returns; end

  def brands
    @brands = Brand.includes(:products).order(:name)
  end
end
