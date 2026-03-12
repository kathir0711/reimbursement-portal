Rails.application.routes.draw do
  devise_for :users, controllers: {
    sessions: 'users/sessions',
    registrations: 'users/registrations'
  }

  authenticate :user do
    resources :employees, except: [:show]
    resources :departments, only: [:index, :new, :create]

    resources :bills, only: [:index, :new, :create, :edit, :update] do
      member do
        patch :approve
        patch :reject
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root "pages#home"
end
