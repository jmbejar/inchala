Rails.application.routes.draw do
  resource :session, only: %i[ new create destroy ]

  root "days#show"

  resources :days, only: %i[ index show update ], param: :date, path: "dias" do
    member do
      post :close
      post :reopen
    end
    resources :ticks, only: :create
  end

  resource :summary, only: :show, path: "resumen"
  get "ajustes" => "settings#edit", as: :edit_settings
  patch "ajustes" => "settings#update", as: :settings
  resources :items, only: %i[ create update destroy ]

  get "up" => "rails/health#show", as: :rails_health_check
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
