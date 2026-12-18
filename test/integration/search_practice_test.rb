require "test_helper"

class SearchPracticeTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    Rails.application.load_seed
    @osaka = User.find_by!(name: "大阪 大")
    @tokyo = User.find_by!(name: "東京 都")
  end

  test "seeds are repeatable and assign the right authors" do
    assert_no_difference [ "User.count", "Post.count" ] do
      Rails.application.load_seed
    end
    assert_equal 3, User.count
    assert_equal [ @osaka.id, @tokyo.id, @osaka.id ], Post.order(:id).pluck(:user_id)
  end

  test "private screens require login" do
    get root_path
    assert_select "#user_login"
    [ posts_path, mypages_path, mypage_path(@osaka), new_post_path, post_path(Post.first) ].each do |url|
      get url
      assert_redirected_to root_path
    end
    assert_no_difference "Post.count" do
      post posts_path, params: { post: { title: "題", content: "本文" } }
      assert_redirected_to root_path
    end
  end

  test "signup, logout, failed login and both valid login keys" do
    get new_user_registration_path
    assert_select "input#user_name"
    fields = { name: "テスト", email: "new@example.com", password: "test1234", password_confirmation: "test1234" }
    assert_difference "User.count" do
      post user_registration_path, params: { user: fields }
    end
    assert_redirected_to posts_path
    delete destroy_user_session_path
    assert_redirected_to root_path
    post user_session_path, params: { user: { login: "テスト", password: "invalid" } }
    assert_select "[role=alert]"
    [ "テスト", "NEW@example.com" ].each do |login|
      post user_session_path, params: { user: { login: login, password: "test1234" } }
      assert_redirected_to posts_path
      delete destroy_user_session_path
    end
  end

  test "duplicate registration shows Japanese errors" do
    post user_registration_path, params: { user: { name: @osaka.name, email: @osaka.email, password: "short" } }
    assert_response :unprocessable_content
    assert_select "li", "名前はすでに使用されています"
    assert_select "li", "パスワードは6文字以上で入力してください"
  end

  test "post title and content use substring AND with blank and empty results" do
    sign_in @osaka
    [
      [ "", "", %w[投稿1 投稿2 投稿3] ],
      [ "1", "", %w[投稿1] ],
      [ "", "つ目", %w[投稿2 投稿3] ],
      [ "投稿3", "つ目", %w[投稿3] ],
      [ "投稿1", "つ目", [] ],
      [ "%", "", [] ],
      [ "", "_", [] ],
      [ "   ", "最初", %w[投稿1] ]
    ].each do |title, content, expected|
      get posts_path, params: { q: { title_cont: title, content_cont: content } }
      assert_response :success
      assert_equal expected, css_select("tbody td:first-child").map(&:text)
      assert_select "p", "該当する投稿はありません。" if expected.empty?
    end
  end

  test "names with a literal underscore" do
    sign_in @osaka
    User.create!(name: "A_B", email: "a_b@example.com", password: "password")
    get mypages_path, params: { q: { name_cont: "_" } }
    assert_select "tbody tr", count: 1
    assert_select "tbody td", "A_B"
  end

  test "name search and private addresses" do
    sign_in @osaka
    get mypages_path, params: { q: { name_cont: "大" } }
    assert_select "tbody tr", count: 1
    assert_select "a[href=?]", mypage_path(@osaka), text: "投稿詳細"
    get mypages_path, params: { q: { email_cont: "tokyo" } }
    assert_select "tbody tr", count: 3
    get mypages_path, params: { q: { name_cont: "不一致" } }
    assert_select "p", "該当するユーザーはいません。"
    get mypage_path(@tokyo)
    assert_select "tbody tr", count: 1
    assert_not_includes response.body, @tokyo.email
    get mypage_path(@osaka)
    assert_select "tbody tr", count: 2
    assert_includes response.body, @osaka.email
  end

  test "new post belongs to signed-in author and escapes HTML" do
    sign_in @osaka
    get new_post_path
    assert_select "textarea#post_content"
    assert_no_difference "Post.count" do
      post posts_path, params: { post: { title: " ", content: "" } }
      assert_response :unprocessable_content
    end
    assert_difference "Post.count" do
      post posts_path, params: { post: { title: "新規", content: "<script>test</script>", user_id: @tokyo.id } }
    end
    assert_redirected_to posts_path
    assert_equal @osaka, Post.last.user
    get post_path(Post.last)
    assert_select "main script", count: 0
    assert_select "span.content", "<script>test</script>"
  end
end
