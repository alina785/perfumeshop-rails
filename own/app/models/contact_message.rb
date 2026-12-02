class ContactMessage < ApplicationRecord                 # [ЗГЕНЕРОВАНО] rails g model ContactMessage
  # ---- власний код: зворотний зв'язок (завдання курсової №5) ----
  attribute :handled, :boolean, default: false            # чи опрацьовано менеджером

  before_validation { self.email = email.to_s.strip.downcase }

  validates :name, presence: true, length: { in: 2..60 }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :body, presence: true, length: { in: 10..2000 }
end
