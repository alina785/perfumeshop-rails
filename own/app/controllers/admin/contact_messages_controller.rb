class Admin::ContactMessagesController < Admin::BaseController   # [ЗГЕНЕРОВАНО] rails g controller Admin::ContactMessages index
  # ---- власний код: перегляд звернень клієнтів ----
  def index
    @messages = ContactMessage.order(:handled, created_at: :desc)
  end

  def update
    ContactMessage.find(params[:id]).update!(handled: true)
    redirect_to admin_contact_messages_path, notice: "Звернення позначено як опрацьоване"
  end

  def destroy
    ContactMessage.find(params[:id]).destroy
    redirect_to admin_contact_messages_path, notice: "Звернення видалено"
  end
end
