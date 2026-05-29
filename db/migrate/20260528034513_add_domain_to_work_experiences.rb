class AddDomainToWorkExperiences < ActiveRecord::Migration[8.1]
  def change
    add_column :work_experiences, :domain, :string
  end
end
