class AddNameAndLinkedinUrlToPortfolios < ActiveRecord::Migration[8.1]
  def change
    add_column :portfolios, :name, :string
    add_column :portfolios, :linkedin_url, :string
  end
end
