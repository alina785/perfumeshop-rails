class Product < ApplicationRecord                        # [ЗГЕНЕРОВАНО] rails g model Product
  belongs_to :brand                                       # [ЗГЕНЕРОВАНО] (brand:references)

  # ---- власний код ----
  GENDERS  = { "female" => "Жіночі", "male" => "Чоловічі", "unisex" => "Унісекс" }.freeze
  KINDS    = { "parfum" => "Парфумована вода", "toilette" => "Туалетна вода", "cologne" => "Одеколон",
               "set" => "Набір" }.freeze
  FAMILIES = %w[Цитрусові Квіткові Деревні Східні Фужерні].freeze

  has_many :variants, -> { order(:volume) }, dependent: :destroy   # зв'язок 1 : багато
  has_many :reviews,   dependent: :destroy
  has_many :favorites, dependent: :destroy
  accepts_nested_attributes_for :variants, allow_destroy: true,
                                reject_if: ->(attrs) { attrs["price"].blank? }

  attribute :archived, :boolean, default: false

  validates :name, presence: true
  validates :gender, inclusion: { in: GENDERS.keys }
  validates :kind, inclusion: { in: KINDS.keys }
  validate  :must_have_variant

  scope :active, -> { where(archived: false) }
  scope :newest, -> { order(created_at: :desc) }

  def min_price   = variants.map(&:price).min
  def in_stock?   = variants.any? { |v| v.stock.to_i > 0 }

  # Середній рейтинг перераховується автоматично з опублікованих відгуків (FR-048)
  def average_rating
    ratings = reviews.select(&:approved).map(&:rating)
    ratings.empty? ? nil : (ratings.sum.to_f / ratings.size).round(1)
  end

  # «Схожі товари»: той самий бренд або та сама родина нот (FR-052)
  def similar(limit = 4)
    Product.active.where.not(id: id)
           .where("brand_id = ? OR family = ?", brand_id, family)
           .includes(:brand, :variants, :reviews).limit(limit)
  end

  private

  def must_have_variant
    return if variants.reject(&:marked_for_destruction?).any?
    errors.add(:variants, "потрібно вказати хоча б один об'єм із ціною")
  end
end
