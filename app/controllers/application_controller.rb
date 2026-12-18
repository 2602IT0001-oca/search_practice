class ApplicationController < ActionController::Base
  before_action :require_login, unless: :devise_controller?
  before_action :configure_registration, if: :devise_controller?

  protected

  def require_login
    redirect_to root_path unless user_signed_in?
  end

  def configure_registration
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :name, :email ])
  end

  def after_sign_in_path_for(_user)
    posts_path
  end

  def after_sign_out_path_for(_scope)
    root_path
  end
end
