Rails.application.routes.draw do
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  root "analyses#new"
  resources :analyses, only: %i[new create]

  get "up" => "rails/health#show", as: :rails_health_check
end
