Rails.application.routes.draw do
  root "pages#home"

  resource :session, only: %i[new create destroy]
  resource :registration, only: %i[new create]
  resources :passwords, param: :token, only: %i[new create edit update]

  resources :chats, only: %i[index create show] do
    resources :messages, only: :create do
      post :retry, on: :collection
    end
    resource :plan, only: %i[show create] do
      post :adapt
      resources :check_ins, only: :create
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
