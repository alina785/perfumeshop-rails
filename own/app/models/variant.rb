class Variant < ApplicationRecord                        # [ЗГЕНЕРОВАНО] rails g model Variant
  belongs_to :product                                     # [ЗГЕНЕРОВАНО] (product:references)

  # ---- власний код ----
  attribute :stock, :integer, default: 0
  validates :volume, numericality: { only_integer: true, greater_than: 0 }
  validates :price,  numericality: { greater_than_or_equal_to: 0 }       # BR-01
  validates :stock,  numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
