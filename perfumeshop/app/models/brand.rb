class Brand < ApplicationRecord                          # [ЗГЕНЕРОВАНО] rails g model Brand
  # ---- власний код ----
  has_many :products, dependent: :restrict_with_error     # BR-09: бренд із товарами видаляти заборонено
  validates :name, presence: true, uniqueness: true
end
