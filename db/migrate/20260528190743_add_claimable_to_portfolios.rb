class AddClaimableToPortfolios < ActiveRecord::Migration[8.1]
  def change
    add_column :portfolios, :claimable,   :boolean, default: false, null: false
    add_column :portfolios, :claim_token, :string
    add_index  :portfolios, :claim_token, unique: true
  end
end
