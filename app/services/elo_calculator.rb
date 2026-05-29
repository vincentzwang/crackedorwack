class EloCalculator
  K_FACTOR = 32

  def initialize(matchup)
    @matchup = matchup
    @winner  = matchup.winner_portfolio
    @loser   = matchup.loser_portfolio
  end

  def call
    winner_expected = expected_score(@winner.elo_rating, @loser.elo_rating)
    loser_expected  = expected_score(@loser.elo_rating,  @winner.elo_rating)

    new_winner_rating = updated_rating(@winner.elo_rating, actual: 1.0, expected: winner_expected)
    new_loser_rating  = updated_rating(@loser.elo_rating,  actual: 0.0, expected: loser_expected)

    ActiveRecord::Base.transaction do
      @winner.update!(elo_rating: new_winner_rating)
      @loser.update!(elo_rating: new_loser_rating)

      EloSnapshot.create!(portfolio: @winner, elo_rating: new_winner_rating, matchup_id: @matchup.id)
      EloSnapshot.create!(portfolio: @loser,  elo_rating: new_loser_rating,  matchup_id: @matchup.id)
    end
  end

  private

  # Probability that `rating_a` beats `rating_b`.
  def expected_score(rating_a, rating_b)
    1.0 / (1.0 + 10.0**((rating_b - rating_a) / 400.0))
  end

  def updated_rating(current_rating, actual:, expected:)
    (current_rating + K_FACTOR * (actual - expected)).round
  end
end
