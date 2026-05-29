class PortfoliosController < ApplicationController
  before_action :require_login,     only: [:new, :create, :edit, :update, :claim]
  before_action :set_own_portfolio, only: [:edit, :update]

  def index
    @program    = params[:program].presence
    @portfolios = Portfolio.by_program(@program).order(elo_rating: :desc)
  end

  def new
    @portfolio = Portfolio.new
  end

  def create
    @portfolio = current_user.portfolios.build(portfolio_params)
    if @portfolio.save
      redirect_to portfolio_path(@portfolio), notice: "Portfolio created! Time to get roasted."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @portfolio = Portfolio.find(params[:id])
  end

  def edit; end

  def update
    if @portfolio.update(portfolio_params)
      redirect_to portfolio_path(@portfolio), notice: "Profile updated!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def claim
    @portfolio = Portfolio.find(params[:id])
    if !@portfolio.claimable?
      redirect_to portfolio_path(@portfolio), alert: "This profile cannot be claimed."
    elsif @portfolio.user == current_user
      redirect_to portfolio_path(@portfolio), notice: "This is already your profile."
    else
      @portfolio.update!(user: current_user, claimable: false)
      redirect_to portfolio_path(@portfolio), notice: "Profile claimed! Welcome to the arena."
    end
  end

  def parse
    text = extract_text_from_params
    result = AiResumeParser.new(text).call
    render json: result
  rescue AiResumeParser::ParsingError => e
    render json: { error: e.message }, status: :unprocessable_entity
  rescue => e
    render json: { error: "Something went wrong: #{e.message}" }, status: :internal_server_error
  end

  private

  def set_own_portfolio
    @portfolio = current_user.portfolios.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to portfolios_path, alert: "Portfolio not found or you don't own it."
  end

  def portfolio_params
    params.require(:portfolio).permit(
      :name, :linkedin_url, :program, :title, :flex_stat, :grindset_quote, :resume_pdf, :remove_resume,
      educations_attributes:       [:id, :school, :degree, :field_of_study, :graduation_year, :_destroy],
      work_experiences_attributes: [:id, :company, :role, :domain, :start_year, :end_year, :description, :_destroy]
    )
  end

  def extract_text_from_params
    if params[:resume_file].present?
      extract_pdf_text(params[:resume_file])
    elsif params[:linkedin_url].present?
      extract_url_text(params[:linkedin_url])
    elsif params[:raw_text].present?
      params[:raw_text]
    else
      raise AiResumeParser::ParsingError, "Please upload a PDF or provide a URL / text."
    end
  end

  def extract_pdf_text(file)
    reader = PDF::Reader.new(file.path)
    text = reader.pages.map(&:text).join("\n").strip
    raise AiResumeParser::ParsingError, "Could not extract text from this PDF." if text.blank?
    text
  rescue PDF::Reader::MalformedPDFError, PDF::Reader::UnsupportedFeatureError => e
    raise AiResumeParser::ParsingError, "Could not read PDF: #{e.message}"
  end

  def extract_url_text(url)
    uri = URI.parse(url)
    raise AiResumeParser::ParsingError, "Invalid URL." unless uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 8, read_timeout: 10) do |http|
      http.get(uri.request_uri, "User-Agent" => "Mozilla/5.0 (compatible; ResumeParser/1.0)")
    end

    if response.code == "999" || response.code.start_with?("4", "5")
      raise AiResumeParser::ParsingError, "LINKEDIN_BLOCKED"
    end
    raise AiResumeParser::ParsingError, "Could not fetch that URL (status #{response.code})." unless response.is_a?(Net::HTTPSuccess)

    doc = Nokogiri::HTML(response.body)
    doc.css("script, style, nav, footer, header, aside").remove
    text = doc.css("body").text.gsub(/\s+/, " ").strip
    raise AiResumeParser::ParsingError, "Page appears to require a login (LinkedIn blocks scraping). Try pasting your profile text instead." if text.length < 200

    text.truncate(8000)
  rescue URI::InvalidURIError
    raise AiResumeParser::ParsingError, "Invalid URL format."
  rescue Net::OpenTimeout, Net::ReadTimeout
    raise AiResumeParser::ParsingError, "Request timed out. Try pasting your profile text instead."
  end
end
