class MypagesController < ApplicationController
  def index
    @q = User.ransack(params.permit(q: [ :name_cont ])[:q])
    @users = User.search_results(@q)
  end

  def show
    @user = User.find(params[:id])
    @posts = @user.posts.order(:id)
  end
end
