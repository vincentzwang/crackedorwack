class Admin::PortfoliosController < Admin::BaseController
  def index
    redirect_to admin_root_path
  end

  def destroy
    Portfolio.find(params[:id]).destroy
    redirect_to admin_root_path, notice: "Portfolio deleted."
  end

  def reset_elo
    p = Portfolio.find(params[:id])
    p.update!(elo_rating: 1200)
    p.elo_snapshots.delete_all
    redirect_to admin_root_path, notice: "Elo reset for #{p.name.presence || p.title}."
  end

  def toggle_claimable
    p = Portfolio.find(params[:id])
    p.update!(claimable: !p.claimable)
    redirect_to admin_root_path, notice: "Claimable set to #{p.claimable} for #{p.name.presence || p.title}."
  end
end
