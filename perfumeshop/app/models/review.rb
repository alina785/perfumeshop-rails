class Review < ApplicationRecord                         # [ЗГЕНЕРОВАНО] rails g model Review
  belongs_to :user                                        # [ЗГЕНЕРОВАНО]
  belongs_to :product                                     # [ЗГЕНЕРОВАНО]

  # ---- власний код ----
  attribute :approved, :boolean, default: false           # відгук проходить модерацію (FR-047)
  validates :rating, inclusion: { in: 1..5, message: "має бути від 1 до 5" }
  validates :body, presence: true
  validates :user_id, uniqueness: { scope: :product_id, message: "— ви вже залишили відгук на цей товар" }   # BR-05
end
