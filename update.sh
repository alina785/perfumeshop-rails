#!/usr/bin/env bash
# Оновлення вже створеного проєкту PerfumeShop до версії курсової роботи:
# нові бренди й зображення, зворотний зв'язок, вибір доставки, оплата карткою (демо), новий дизайн.
# Запуск з папки perfumeshop (де лежать own/ і perfumeshop/):  bash update.sh
set -e
cd "$(dirname "$0")"
cd perfumeshop

# --- нові таблиці [ЗГЕНЕРОВАНО] ---
rails g model ContactMessage name:string email:string subject:string body:text handled:boolean
rails g migration AddPaidToOrders paid:boolean
rails g controller Contacts new --skip-routes
rails g controller Admin::ContactMessages index --skip-routes

# --- накладаємо власний код [ВЛАСНИЙ КОД] ---
cp -R ../own/. .

rails db:migrate db:seed
echo "Готово. Запуск: rails server  ->  http://localhost:3000"
