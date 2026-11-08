Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  resource :player, only: %i[ new create ]

  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"
end
