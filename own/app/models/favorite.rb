class Favorite < ApplicationRecord                       # [ЗГЕНЕРОВАНО] rails g model Favorite
  belongs_to :user                                        # [ЗГЕНЕРОВАНО]
  belongs_to :product                                     # [ЗГЕНЕРОВАНО]

  # ---- власний код ----
  validates :product_id, uniqueness: { scope: :user_id }  # один товар — один раз в обраному
end
