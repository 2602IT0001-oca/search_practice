class User < ApplicationRecord
  include Searchable

  devise :database_authenticatable, :registerable, :validatable
  has_many :posts, dependent: :destroy
  attr_accessor :login

  normalizes :name, with: ->(name) { name.strip }
  validates :name, presence: true, uniqueness: true,
                   format: { without: /@/, message: "に@は使えません" }

  def self.find_for_database_authentication(conditions)
    login = conditions[:login].to_s.strip
    return if login.empty?

    login.include?("@") ? find_by(email: login.downcase) : find_by(name: login)
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[name]
  end
end
