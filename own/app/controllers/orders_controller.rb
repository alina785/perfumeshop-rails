class OrdersController < ApplicationController           # [ЗГЕНЕРОВАНО] rails g controller Orders
  # ---- власний код ----
  before_action :require_login, only: [:index, :cancel]

  def index
    @orders = current_user.orders.order(created_at: :desc)
  end

  def new
    return redirect_to(cart_path, alert: "Кошик порожній") if cart_lines.empty?
    @order = Order.new(contact_name: current_user&.full_name, contact_phone: current_user&.phone,
                       contact_email: current_user&.email, delivery_type: "nova_poshta", payment_method: "cod")
  end

  def create
    return redirect_to(cart_path, alert: "Кошик порожній") if cart_lines.empty?

    @order = Order.new(order_params)
    # BR-03: якщо email гостя збігається з існуючим клієнтом — замовлення прив'язується до нього
    @order.user = current_user || User.find_by(email: @order.contact_email.to_s.strip.downcase)
    subtotal = cart_subtotal
    @order.shipping_cost = Order.shipping_for(@order.delivery_type, subtotal)
    @order.total = subtotal + @order.shipping_cost

    # Оплата карткою — демо-режим: дані картки лише перевіряються й ніде не зберігаються (NFR-S4)
    card_ok = @order.payment_method != "card" || card_valid?
    if !card_ok
      @order.valid?
      @order.errors.add(:base, "Некоректні дані картки. Для демо: 4242 4242 4242 4242, термін у майбутньому, CVV — 3 цифри")
      render :new, status: :unprocessable_entity
    else
      @order.paid = (@order.payment_method == "card")
      if place_order(@order)
        session[:cart] = {}
        session[:last_order_id] = @order.id
        redirect_to @order, notice: (@order.paid ? "Оплату прийнято, замовлення оформлено" : "Дякуємо! Замовлення оформлено")
      else
        @cart_lines = nil
        render :new, status: :unprocessable_entity
      end
    end
  end

  def show
    @order = Order.includes(:order_items).find(params[:id])
    allowed = (logged_in? && (@order.user_id == current_user.id || current_user.staff?)) ||
              session[:last_order_id] == @order.id
    forbidden unless allowed
  end

  def cancel
    order = current_user.orders.find(params[:id])
    if order.status == "new"                              # BR-04
      order.cancel!
      redirect_to order, notice: "Замовлення скасовано"
    else
      redirect_to order, alert: "Скасувати можна лише нове замовлення"
    end
  end

  private

  def order_params
    params.require(:order).permit(:contact_name, :contact_phone, :contact_email, :delivery_type,
                                  :city, :delivery_point, :payment_method, :comment)
  end

  # Перевірка картки: 16 цифр і алгоритм Луна, термін дії MM/YY, CVV із 3 цифр
  def card_valid?
    number = params[:card_number].to_s.delete(" ")
    expiry = params[:card_expiry].to_s.strip
    cvv    = params[:card_cvv].to_s.strip
    return false unless number.match?(/\A\d{16}\z/) && luhn_valid?(number)
    return false unless expiry.match?(%r{\A(0[1-9]|1[0-2])/\d{2}\z}) && cvv.match?(/\A\d{3}\z/)
    month, year = expiry.split("/").map(&:to_i)
    Date.new(2000 + year, month, -1) >= Time.zone.today
  end

  def luhn_valid?(number)
    sum = number.reverse.chars.each_with_index.sum do |ch, i|
      d = ch.to_i
      i.odd? ? (d * 2).digits.sum : d
    end
    (sum % 10).zero?
  end

  # Усе в одній транзакції: залишки, збереження замовлення (NFR-P5, NFR-P6)
  def place_order(order)
    return false unless order.valid?
    success = false
    Order.transaction do
      cart_lines.each do |variant, qty|
        variant.lock!
        if variant.stock < qty
          order.errors.add(:base, "Товару «#{variant.product.name}, #{variant.volume} мл» залишилось лише #{variant.stock} шт.")
          raise ActiveRecord::Rollback
        end
        order.order_items.build(product_id: variant.product_id, variant_id: variant.id,
                                product_name: "#{variant.product.brand.name} #{variant.product.name}",
                                volume: variant.volume, price: variant.price, quantity: qty)
        variant.update!(stock: variant.stock - qty)
      end
      order.save!
      success = true
    end
    success
  end
end
