Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Authentication
  get "login", to: "sessions#new", as: :login
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  # Dashboard routes
  get "dashboard", to: "dashboard#home", as: :dashboard
  get "dashboard/manager", to: "dashboard#manager", as: :manager_dashboard
  get "dashboard/employee", to: "dashboard#employee", as: :employee_dashboard

  # Tasks
  resources :tasks do
    member do
      patch :complete
    end
  end

  # Users (for managers to view employees)
  resources :users, only: [:index, :show] do
    member do
      get :stats
    end
  end

  # Root
  root "dashboard#home"
end
