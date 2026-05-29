class CreatePortfolios < ActiveRecord::Migration[8.1]
  def change
    create_table :portfolios do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.string :flex_stat
      t.text :grindset_quote
      t.integer :elo_rating, null: false, default: 1200

      t.timestamps
    end
  end
end
