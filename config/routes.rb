Rails.application.routes.draw do
  root "pages#home"

  resources :policy_documents, only: [ :index, :new, :create, :destroy ]

  resources :chats, only: [ :show ] do
    member do
      post :ask
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
