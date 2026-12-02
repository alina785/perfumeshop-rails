# [ВЛАСНИЙ КОД] Спільний базовий клас адмін-панелі: доступ лише для менеджера й адміністратора
class Admin::BaseController < ApplicationController
  before_action :require_staff
end
