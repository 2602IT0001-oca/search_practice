class Post < ApplicationRecord
  include Searchable

  belongs_to :user
  validates :title, :content, presence: true

  def self.ransackable_attributes(_auth_object = nil)
    %w[title content]
  end
end
