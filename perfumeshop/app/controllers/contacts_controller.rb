class ContactsController < ApplicationController         # [ЗГЕНЕРОВАНО] rails g controller Contacts new
  # ---- власний код: форма зворотного зв'язку ----
  def new
    @message = ContactMessage.new(name: current_user&.full_name, email: current_user&.email)
  end

  def create
    @message = ContactMessage.new(message_params)
    if @message.save
      redirect_to contact_path, notice: "Дякуємо! Ваше повідомлення надіслано, ми зв'яжемося з вами"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def message_params = params.require(:contact_message).permit(:name, :email, :subject, :body)
end
