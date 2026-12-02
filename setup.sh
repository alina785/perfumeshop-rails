#!/usr/bin/env bash
# Створення проєкту Ruby on Rails «PerfumeShop» (macOS, термінал)
# Запуск з папки perfumeshop:  bash setup.sh
# Позначки: [ЗГЕНЕРОВАНО] — створює Rails, [ВЛАСНИЙ КОД] — файли з папки own/
set -e
cd "$(dirname "$0")"

# Rails встановлюється один раз, якщо його ще немає
if ! command -v rails >/dev/null 2>&1; then
  gem install rails
fi

rails new perfumeshop --skip-git          # [ЗГЕНЕРОВАНО] каркас проєкту
cd perfumeshop
bundle add bcrypt                          # потрібен для has_secure_password

# --- моделі та міграції [ЗГЕНЕРОВАНО] ---
rails g model Brand name:string
rails g model User first_name:string last_name:string email:string:uniq phone:string password_digest:string role:string
rails g model Product brand:references name:string description:text gender:string kind:string family:string notes_top:string notes_heart:string notes_base:string image_url:string archived:boolean
rails g model Variant product:references volume:integer 'price:decimal{10,2}' stock:integer
rails g model Review user:references product:references rating:integer body:text approved:boolean
rails g model Favorite user:references product:references
rails g model Order user:references number:string status:string contact_name:string contact_phone:string contact_email:string delivery_type:string city:string delivery_point:string payment_method:string 'shipping_cost:decimal{10,2}' 'total:decimal{10,2}' comment:text paid:boolean
rails g model OrderItem order:references product_id:integer variant_id:integer product_name:string volume:integer 'price:decimal{10,2}' quantity:integer
rails g model ContactMessage name:string email:string subject:string body:text handled:boolean

# гість може оформити замовлення без облікового запису: user_id у замовленні необов'язковий
perl -pi -e 's/t\.references :user, null: false/t.references :user, null: true/' db/migrate/*_create_orders.rb

# --- контролери [ЗГЕНЕРОВАНО] ---
rails g controller Home index --skip-routes
rails g controller Products index show --skip-routes
rails g controller Reviews create --skip-routes
rails g controller Carts show --skip-routes
rails g controller Orders index new show --skip-routes
rails g controller Sessions new --skip-routes
rails g controller Users new --skip-routes
rails g controller Profiles show --skip-routes
rails g controller Favorites index --skip-routes
rails g controller Pages about delivery returns brands --skip-routes
rails g controller Admin::Dashboard index --skip-routes
rails g controller Admin::Products index new edit --skip-routes
rails g controller Admin::Orders index show --skip-routes
rails g controller Admin::Reviews index --skip-routes
rails g controller Admin::Users index --skip-routes
rails g controller Contacts new --skip-routes
rails g controller Admin::ContactMessages index --skip-routes
rm -f app/views/reviews/create.html.erb

# --- часовий пояс і українська мова за замовчуванням ---
perl -pi -e 's/^(\s*config\.load_defaults.*)$/$1\n    config.time_zone = "Kyiv"\n    config.i18n.default_locale = :uk\n    config.i18n.fallbacks = { uk: [:en] }/' config/application.rb

# --- накладаємо власний код [ВЛАСНИЙ КОД] ---
cp -R ../own/. .

rails db:migrate db:seed
echo "Готово. Запуск: cd perfumeshop && rails server  ->  http://localhost:3000"
