class User < ApplicationRecord
  has_secure_password

  has_many :portfolios, dependent: :destroy
  has_many :matchups, foreign_key: :voter_id, dependent: :destroy, inverse_of: :voter

  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }

  normalizes :email, with: ->(e) { e.strip.downcase }

  def admin?
    admin
  end
end
