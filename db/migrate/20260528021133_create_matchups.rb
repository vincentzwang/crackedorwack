class CreateMatchups < ActiveRecord::Migration[8.1]
  def change
    create_table :matchups do |t|
      t.references :voter, null: false, foreign_key: { to_table: :users }
      t.references :winner_portfolio, null: false, foreign_key: { to_table: :portfolios }
      t.references :loser_portfolio, null: false, foreign_key: { to_table: :portfolios }

      t.timestamps
    end
  end
end
