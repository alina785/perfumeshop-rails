class Order < ApplicationRecord                          # [ЗГЕНЕРОВАНО] rails g model Order
  belongs_to :user, optional: true                        # гість не має облікового запису

  # ---- власний код ----
  STATUSES = { "new" => "Нове", "confirmed" => "Підтверджено", "shipped" => "Відправлено",
               "completed" => "Виконано", "cancelled" => "Скасовано" }.freeze
  FLOW = %w[new confirmed shipped completed].freeze       # BR-08: статуси лише вперед
  # Вибір доставки (завдання курсової №6) і оплати (завдання №7)
  DELIVERY_TYPES = { "nova_poshta" => "Нова пошта (відділення)", "ukrposhta" => "Укрпошта (відділення)",
                     "courier" => "Кур'єр за адресою", "pickup" => "Самовивіз з магазину" }.freeze
  PAYMENT_METHODS = { "cod" => "Оплата при отриманні", "cash_pickup" => "Готівкою при самовивозі",
                      "card" => "Карткою онлайн (демо-режим)" }.freeze
  FREE_SHIPPING_FROM = 2000                               # BR-06
  SHIPPING_COST = 100

  has_many :order_items, dependent: :destroy

  attribute :status, :string, default: "new"
  attribute :paid, :boolean, default: false               # оплачено карткою онлайн
  before_validation :assign_number, on: :create

  validates :contact_name, :contact_phone, :contact_email, presence: true
  validates :contact_email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :delivery_type, inclusion: { in: DELIVERY_TYPES.keys }
  validates :payment_method, inclusion: { in: PAYMENT_METHODS.keys }
  validates :city, :delivery_point, presence: true, unless: :pickup?   # BR-02
  validates :status, inclusion: { in: STATUSES.keys }
  validate  :payment_matches_delivery

  def pickup? = delivery_type == "pickup"

  def self.shipping_for(delivery_type, subtotal)
    return 0 if delivery_type == "pickup"
    subtotal >= FREE_SHIPPING_FROM ? 0 : SHIPPING_COST
  end

  def next_status = (i = FLOW.index(status)) && FLOW[i + 1]
  def finished?   = %w[completed cancelled].include?(status)

  # Скасування повертає залишки на склад (BR-04, FR-039)
  def cancel!
    transaction do
      order_items.each { |item| Variant.find_by(id: item.variant_id)&.increment!(:stock, item.quantity) }
      update!(status: "cancelled")
    end
  end

  def change_status!(target)
    raise ArgumentError, "Невідомий статус" unless STATUSES.key?(target)
    raise ArgumentError, "Замовлення вже завершено" if finished?

    if target == "cancelled"
      cancel!
    elsif target == next_status
      update!(status: target)
    else
      raise ArgumentError, "Статус можна змінювати лише вперед: наступний — «#{STATUSES[next_status]}»"
    end
  end

  private

  # Унікальний номер формату PF-YYYYMMDD-NNNN
  def assign_number
    return if number.present?
    day = Time.zone.today
    seq = Order.where(created_at: day.beginning_of_day..day.end_of_day).count + 1
    self.number = format("PF-%s-%04d", day.strftime("%Y%m%d"), seq)
  end

  def payment_matches_delivery
    if pickup? && payment_method == "cod"
      errors.add(:payment_method, "для самовивозу оберіть оплату готівкою або карткою")
    elsif !pickup? && payment_method == "cash_pickup"
      errors.add(:payment_method, "оплата готівкою можлива лише при самовивозі")
    end
  end
end
