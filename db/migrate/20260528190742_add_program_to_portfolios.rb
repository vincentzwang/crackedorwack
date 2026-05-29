class AddProgramToPortfolios < ActiveRecord::Migration[8.1]
  def change
    add_column :portfolios, :program, :string
  end
end
