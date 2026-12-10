require "sidekiq/web"

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"

  resources :endpoints, only: [ :create ]

  get "/e/:token", to: "endpoints#show", as: :endpoint
  get "/e/:token/requests/:id", to: "webhook_requests#show", as: :endpoint_webhook_request

  match "/hooks/:token", to: "hooks#create", via: [ :get, :post, :put, :patch, :delete ], as: :hook

  if Rails.env.development?
    mount Sidekiq::Web => "/sidekiq"
  end
end
