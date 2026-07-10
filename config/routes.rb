Rails.application.routes.draw do
  root "uploads#index"

  resources :members, only: %i[edit index show update]
  resources :uploads, only: %i[create index show]

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
