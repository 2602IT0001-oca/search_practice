# 課題用の共通パスワードを本番環境に登録しない。
unless Rails.env.production?
  ActiveRecord::Base.transaction do
    osaka, tokyo, _hokkaido = [
      [ "大阪 大", "oosaka@email.com" ],
      [ "東京 都", "tokyo@email.com" ],
      [ "北海 道", "hokkaido@email.com" ]
    ].map do |name, email|
      User.find_or_create_by!(email: email) do |user|
        user.name = name
        user.password = "password"
      end
    end

    osaka.posts.find_or_create_by!(title: "投稿1", content: "最初の投稿")
    tokyo.posts.find_or_create_by!(title: "投稿2", content: "2つ目の投稿")
    osaka.posts.find_or_create_by!(title: "投稿3", content: "3つ目の投稿")
  end
end
