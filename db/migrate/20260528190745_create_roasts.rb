class CreateRoasts < ActiveRecord::Migration[8.1]
  def change
    create_table :roasts do |t|
      t.references :portfolio, null: false, foreign_key: true
      t.string :content, null: false

      t.timestamps
    end
  end
end
