class EloSnapshot < ApplicationRecord
  belongs_to :portfolio

  scope :recent, -> { order(created_at: :asc) }
end
