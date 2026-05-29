class CreateWorkExperiences < ActiveRecord::Migration[8.1]
  def change
    create_table :work_experiences do |t|
      t.references :portfolio, null: false, foreign_key: true
      t.string :company
      t.string :role
      t.integer :start_year
      t.integer :end_year
      t.text :description

      t.timestamps
    end
  end
end
