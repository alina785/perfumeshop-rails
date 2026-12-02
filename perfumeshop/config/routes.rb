# [ВЛАСНИЙ КОД] Маршрутизація: зіставлення URL з діями контролерів
Rails.application.routes.draw do
  root "home#index"

  # Каталог і картка товару; відгуки вкладені в товар
  resources :products, only: [:index, :show] do
    resources :reviews, only: :create
  end

  # Кошик зберігається в сесії, тому це одиничний ресурс (resource)
  resource :cart, only: :show do
    post :add
    patch :update_item
    delete :remove_item
    delete :clear
  end

  resources :orders, only: [:index, :new, :create, :show] do
    patch :cancel, on: :member
  end

  resources :favorites, only: [:index, :create, :destroy]
  resource :profile, only: [:show, :update]

  # Реєстрація та вхід з іменованими маршрутами (as)
  get    "register", to: "users#new",       as: :register
  post   "register", to: "users#create"
  get    "login",    to: "sessions#new",    as: :login
  post   "login",    to: "sessions#create"
  delete "logout",   to: "sessions#destroy", as: :logout

  # Зворотний зв'язок
  get  "contact", to: "contacts#new", as: :contact
  post "contact", to: "contacts#create"

  # Статичні сторінки
  get "about",    to: "pages#about",    as: :about
  get "delivery", to: "pages#delivery", as: :delivery
  get "returns",  to: "pages#returns",  as: :returns
  get "brands",   to: "pages#brands",   as: :brands

  # Адмін-панель (namespace: URL /admin/..., контролери Admin::...)
  namespace :admin do
    root "dashboard#index"
    resources :products, except: :show
    resources :orders,   only: [:index, :show, :update]
    resources :reviews,  only: [:index, :update, :destroy]
    resources :users,    only: [:index, :update]
    resources :contact_messages, only: [:index, :update, :destroy]
  end
end
