class Matchup < ApplicationRecord
  belongs_to :voter, class_name: "User", foreign_key: :voter_id, inverse_of: :matchups

  belongs_to :winner_portfolio,
             class_name: "Portfolio",
             foreign_key: :winner_portfolio_id,
             inverse_of: :won_matchups

  belongs_to :loser_portfolio,
             class_name: "Portfolio",
             foreign_key: :loser_portfolio_id,
             inverse_of: :lost_matchups

  validate :portfolios_must_differ

  after_create :update_elo_ratings

  private

  def portfolios_must_differ
    return unless winner_portfolio_id == loser_portfolio_id

    errors.add(:base, "A portfolio cannot be matched against itself")
  end

  def update_elo_ratings
    EloCalculator.new(self).call
  end
end
