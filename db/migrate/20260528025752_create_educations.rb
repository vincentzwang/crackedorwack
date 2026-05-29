class CreateEducations < ActiveRecord::Migration[8.1]
  def change
    create_table :educations do |t|
      t.references :portfolio, null: false, foreign_key: true
      t.string :school
      t.string :degree
      t.string :field_of_study
      t.integer :graduation_year

      t.timestamps
    end
  end
end
