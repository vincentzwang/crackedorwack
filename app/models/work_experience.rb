class WorkExperience < ApplicationRecord
  belongs_to :portfolio

  validates :company, :role, presence: true

  default_scope { order(Arel.sql("COALESCE(end_year, 9999) DESC, start_year DESC")) }

  after_save :auto_lookup_domain

  def years
    from = start_year || "?"
    to   = end_year   || "Present"
    "#{from} – #{to}"
  end

  private

  def auto_lookup_domain
    return if domain.present?
    return if company.blank?

    found = DomainLookupService.call(company)
    update_column(:domain, found) if found.present?
  end
end
