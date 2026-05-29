namespace :portfolios do
  desc "Backfill EloSnapshot history by replaying all matchups in chronological order"
  task backfill_elo_snapshots: :environment do
    if EloSnapshot.any?
      puts "Snapshots already exist (#{EloSnapshot.count}). Delete them first with EloSnapshot.delete_all if you want to re-run."
      next
    end

    matchups = Matchup.order(:created_at)
    puts "Replaying #{matchups.count} matchups to build Elo history..."

    # Start every portfolio at 1200
    ratings = Portfolio.all.pluck(:id).index_with { 1200 }
    k = 32

    matchups.each do |m|
      w_id = m.winner_portfolio_id
      l_id = m.loser_portfolio_id

      r_w = ratings[w_id] || 1200
      r_l = ratings[l_id] || 1200

      exp_w = 1.0 / (1.0 + 10.0 ** ((r_l - r_w) / 400.0))
      exp_l = 1.0 / (1.0 + 10.0 ** ((r_w - r_l) / 400.0))

      new_w = (r_w + k * (1.0 - exp_w)).round
      new_l = (r_l + k * (0.0 - exp_l)).round

      ratings[w_id] = new_w
      ratings[l_id] = new_l

      EloSnapshot.create!(portfolio_id: w_id, elo_rating: new_w, matchup_id: m.id, created_at: m.created_at)
      EloSnapshot.create!(portfolio_id: l_id, elo_rating: new_l, matchup_id: m.id, created_at: m.created_at)
    end

    puts "Created #{EloSnapshot.count} snapshots."
  end
end
