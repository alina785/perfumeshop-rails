class OrderItem < ApplicationRecord                      # [ЗГЕНЕРОВАНО] rails g model OrderItem
  belongs_to :order                                       # [ЗГЕНЕРОВАНО]

  # ---- власний код ----
  # Назва, об'єм і ціна копіюються в позицію на момент замовлення (NFR-D3, FR-034)
  def line_total = price * quantity
end
