Rails.application.routes.draw do
  root "home#index"
  get "logo/:domain", to: "logos#show", as: :company_logo, constraints: { domain: /[^\/]+/ }

  get    "signup",  to: "users#new",        as: :signup
  post   "signup",  to: "users#create"

  get    "login",   to: "sessions#new",     as: :login
  post   "login",   to: "sessions#create"
  delete "logout",  to: "sessions#destroy", as: :logout

  resources :matchups, only: [:new, :create]
  get  "bulk_upload", to: "bulk_uploads#new",    as: :bulk_upload
  post "bulk_upload", to: "bulk_uploads#create"
  delete "matchups/reset",        to: "matchups#reset",        as: :reset_matchups
  post   "matchups/toggle_blind", to: "matchups#toggle_blind", as: :toggle_blind_matchups

  resources :portfolios, only: [:index, :new, :create, :show, :edit, :update] do
    collection { post :parse }
    member     { post :claim }
  end

  resources :roasts, only: [:create, :destroy]

  namespace :admin do
    root to: "dashboard#index"
    resources :portfolios, only: [:index, :destroy] do
      member do
        post :reset_elo
        post :toggle_claimable
      end
    end
    resources :users, only: [:index] do
      member { post :toggle_admin }
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
