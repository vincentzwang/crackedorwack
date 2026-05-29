class MatchupsController < ApplicationController
  before_action :require_login

  def new
    seen_ids = session[:seen_portfolio_ids] ||= []
    pool = Portfolio.where.not(id: seen_ids).order(Arel.sql("RANDOM()")).limit(2).to_a

    if pool.size < 2
      session[:seen_portfolio_ids] = []
      pool = Portfolio.order(Arel.sql("RANDOM()")).limit(2).to_a
    end

    if pool.size < 2
      redirect_to portfolios_path, alert: "You need at least 2 portfolios in the system before voting can start."
      return
    end

    session[:seen_portfolio_ids] = (session[:seen_portfolio_ids] + pool.map(&:id)).uniq
    @portfolio_a, @portfolio_b = pool
    @blind_mode = session[:blind_mode]
  end

  def create
    @winner = Portfolio.find(params[:winner_portfolio_id])
    @loser  = Portfolio.find(params[:loser_portfolio_id])

    matchup = Matchup.new(
      voter:            current_user,
      winner_portfolio: @winner,
      loser_portfolio:  @loser
    )

    if matchup.save
      redirect_to new_matchup_path, notice: "Vote recorded! Next matchup →"
    else
      redirect_to new_matchup_path, alert: matchup.errors.full_messages.to_sentence
    end
  end

  def reset
    session.delete(:seen_portfolio_ids)
    redirect_to new_matchup_path
  end

  def toggle_blind
    session[:blind_mode] = !session[:blind_mode]
    redirect_to new_matchup_path
  end
end
