class BulkUploadsController < ApplicationController
  before_action :require_login

  def new
    @results = []
  end

  def create
    files = Array(params[:pdfs]).select { |f| f.is_a?(ActionDispatch::Http::UploadedFile) }

    if files.empty?
      flash.now[:alert] = "Please select at least one PDF."
      @results = []
      render :new and return
    end

    @results = files.map { |file| process_pdf(file) }
  end

  private

  def process_pdf(file)
    reader = PDF::Reader.new(file.path)
    text   = reader.pages.map(&:text).join("\n").strip

    raise "Could not extract text from #{file.original_filename}." if text.blank?

    parsed = AiResumeParser.new(text).call

    portfolio = current_user.portfolios.build(
      name:           parsed["name"],
      linkedin_url:   parsed["linkedin_url"],
      title:          parsed["title"].presence || File.basename(file.original_filename, ".pdf"),
      flex_stat:      parsed["flex_stat"],
      grindset_quote: parsed["grindset_quote"],
      claimable:      true
    )

    parsed["work_experiences"]&.each do |we|
      portfolio.work_experiences.build(
        company:     we["company"],
        role:        we["role"],
        domain:      we["domain"],
        start_year:  we["start_year"],
        end_year:    we["end_year"],
        description: we["description"]
      )
    end

    parsed["educations"]&.each do |ed|
      portfolio.educations.build(
        school:          ed["school"],
        degree:          ed["degree"],
        field_of_study:  ed["field_of_study"],
        graduation_year: ed["graduation_year"]
      )
    end

    portfolio.resume_pdf.attach(file)
    portfolio.save!

    { filename: file.original_filename, status: :ok, portfolio: portfolio }
  rescue => e
    { filename: file.original_filename, status: :error, message: e.message.truncate(120) }
  end
end
