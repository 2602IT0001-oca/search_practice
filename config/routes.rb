Rails.application.routes.draw do
  devise_for :users, skip: :registrations
  devise_scope :user do
    root "devise/sessions#new"
    get "users/sign_up", to: "devise/registrations#new", as: :new_user_registration
    post "users", to: "devise/registrations#create", as: :user_registration
  end

  resources :mypages, only: %i[index show]
  resources :posts, only: %i[index show new create]
end
