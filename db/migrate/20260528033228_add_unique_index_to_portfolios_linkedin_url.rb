class AddUniqueIndexToPortfoliosLinkedinUrl < ActiveRecord::Migration[8.1]
  def change
    # Partial index — only enforce uniqueness when linkedin_url is present
    add_index :portfolios, :linkedin_url, unique: true,
              where: "linkedin_url IS NOT NULL AND linkedin_url != ''"
  end
end
