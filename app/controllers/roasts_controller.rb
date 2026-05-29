class RoastsController < ApplicationController
  before_action :require_login

  def create
    @portfolio = Portfolio.find(params[:roast][:portfolio_id])
    @roast = @portfolio.roasts.build(content: params[:roast][:content])
    if @roast.save
      redirect_to portfolio_path(@portfolio, anchor: "roasts"), notice: "Roast dropped 🔥"
    else
      redirect_to portfolio_path(@portfolio, anchor: "roasts"),
                  alert: @roast.errors.full_messages.to_sentence
    end
  end

  def destroy
    @roast = Roast.find(params[:id])
    if current_user.admin?
      @roast.destroy
      redirect_to portfolio_path(@roast.portfolio, anchor: "roasts"), notice: "Roast removed."
    else
      redirect_to portfolio_path(@roast.portfolio), alert: "Not authorized."
    end
  end
end
