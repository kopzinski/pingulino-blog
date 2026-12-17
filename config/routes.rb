Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  namespace :studio, path: "painel" do
    root "posts#index"
    resources :posts, except: %i[show new] do
      member do
        get :preview
      end
    end
  end

  resources :posts, only: :show, param: :slug

  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"
end
