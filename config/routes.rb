Rails.application.routes.draw do
  resource :session
  resource :player, only: %i[ new create edit update ] do
    resource :reset, only: %i[ new create ], controller: "players/resets"
  end
  resources :leaderboards, only: :index
  resource :daily_game, only: :create
  resources :games, only: %i[ create show ] do
    resource :start, only: :create, controller: "games/starts"
    resources :attempts, only: :create, controller: "games/attempts"
    resources :hints, only: :create, controller: "games/hints"
    resource :surrender, only: :create, controller: "games/surrenders"
  end

  resource :how_to_play, only: :show, controller: "how_to_play"
  resource :chatbot, only: %i[ show update ]

  get "up" => "rails/health#show", as: :rails_health_check

  resource :streak, only: :show, controller: "streaks"

  root "home#index"

  namespace :admin do
    root "dashboard#show"
    resource :scoring, only: %i[ show update ]
    resource :setting, only: :update
    resources :cryptics, only: %i[ index update ]
    resource :statistics, only: :show, controller: "statistics"
    resources :users, only: %i[ index new create edit update ] do
      member do
        patch :deactivate
        patch :activate
      end
    end
    resources :synchronizations, only: %i[ index create show ]
    resources :players, only: :index do
      member do
        patch :hide
        patch :unhide
      end
      collection do
        post :reset_leaderboard
      end
    end
    resources :blocked_names, only: %i[ create destroy ]
  end
end
