class Roast < ApplicationRecord
  belongs_to :portfolio

  validates :content, presence: true, length: { maximum: 280 }

  default_scope { order(created_at: :desc) }
end
