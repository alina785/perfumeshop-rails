class User < ApplicationRecord                           # [ЗГЕНЕРОВАНО] rails g model User
  # ---- власний код ----
  has_secure_password                                     # bcrypt-хеш у password_digest (FR-004)

  ROLES = %w[customer manager admin].freeze
  attribute :role, :string, default: "customer"           # FR-005: нова роль — клієнт

  has_many :orders, dependent: :nullify
  has_many :favorites, dependent: :destroy
  has_many :favorite_products, through: :favorites, source: :product   # зв'язок багато-до-багатьох
  has_many :reviews, dependent: :destroy

  before_validation { self.email = email.to_s.strip.downcase }          # NFR-D1

  validates :first_name, :last_name, presence: true, length: { in: 2..50 }
  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, format: { with: /\A\+380\d{9}\z/, message: "має формат +380XXXXXXXXX" }, allow_blank: true
  validates :role, inclusion: { in: ROLES }
  validates :password, length: { minimum: 8 },
                       format: { with: /\A(?=.*[A-Za-z])(?=.*\d).+\z/, message: "має містити літери й цифри" },
                       allow_nil: true                    # FR-003

  def full_name = "#{first_name} #{last_name}"
  def manager? = role == "manager"
  def admin?   = role == "admin"
  def staff?   = manager? || admin?
end
