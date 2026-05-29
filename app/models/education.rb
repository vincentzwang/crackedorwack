class Education < ApplicationRecord
  belongs_to :portfolio

  validates :school, presence: true

  default_scope { order(graduation_year: :desc) }
end
