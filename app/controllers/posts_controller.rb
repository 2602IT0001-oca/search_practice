class PostsController < ApplicationController
  def index
    filters = params.permit(q: [ :title_cont, :content_cont ])[:q]
    @q = Post.ransack(filters)
    @posts = Post.search_results(@q)
  end

  def new
    @post = current_user.posts.build
  end

  def create
    @post = current_user.posts.build(params.expect(post: [ :title, :content ]))
    if @post.save
      redirect_to posts_path, notice: "投稿しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  def show
    @post = Post.find(params[:id])
  end
end
