class CreateEloSnapshots < ActiveRecord::Migration[8.1]
  def change
    create_table :elo_snapshots do |t|
      t.references :portfolio, null: false, foreign_key: true
      t.integer :elo_rating
      t.integer :matchup_id

      t.timestamps
    end
  end
end
