class Admin::DashboardController < Admin::BaseController
  def index
    @portfolios  = Portfolio.order(elo_rating: :desc).includes(:user)
    @users       = User.order(created_at: :desc)
    @matchup_count = Matchup.count
    @roast_count   = Roast.count
  end
end
