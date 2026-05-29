class Portfolio < ApplicationRecord
  PROGRAMS = %w[MBA MiM MiF PhD Other].freeze

  belongs_to :user

  has_many :won_matchups,
           class_name: "Matchup",
           foreign_key: :winner_portfolio_id,
           dependent: :destroy,
           inverse_of: :winner_portfolio

  has_many :lost_matchups,
           class_name: "Matchup",
           foreign_key: :loser_portfolio_id,
           dependent: :destroy,
           inverse_of: :loser_portfolio

  has_many :educations,       dependent: :destroy
  has_many :work_experiences, dependent: :destroy
  has_many :elo_snapshots,    dependent: :destroy
  has_many :roasts,           dependent: :destroy

  accepts_nested_attributes_for :educations,       allow_destroy: true, reject_if: :all_blank
  accepts_nested_attributes_for :work_experiences, allow_destroy: true, reject_if: :all_blank

  has_one_attached :resume_pdf

  attr_accessor :remove_resume
  after_save { resume_pdf.purge if remove_resume == "1" }

  before_validation :normalise_linkedin_url
  before_create     :generate_claim_token

  validates :title, presence: true
  validates :elo_rating, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :linkedin_url, uniqueness: { case_sensitive: false, message: "already has a profile — duplicate rejected" },
                           allow_blank: true
  validates :program, inclusion: { in: PROGRAMS }, allow_blank: true

  # ── Scopes ───────────────────────────────────────────────────────────
  scope :by_program, ->(p) { p.present? ? where(program: p) : all }

  # ── Weekly Elo ───────────────────────────────────────────────────────
  def weekly_elo_change
    week_ago_snap = elo_snapshots.where("created_at <= ?", 7.days.ago).order(created_at: :desc).first
    return nil unless week_ago_snap
    elo_rating - week_ago_snap.elo_rating
  end

  # ── Achievements ─────────────────────────────────────────────────────
  def achievements
    badges = []
    wins   = won_matchups.count
    games  = total_matchups
    streak = win_streak

    badges << { emoji: "🥊", name: "First Blood",   desc: "Won your first matchup" }         if wins >= 1
    badges << { emoji: "🔥", name: "On a Tear",     desc: "5+ win streak" }                  if streak >= 5
    badges << { emoji: "💪", name: "Grinder",       desc: "Played 20+ matchups" }            if games >= 20
    badges << { emoji: "👑", name: "King Slayer",   desc: "Beat someone 200+ Elo higher" }   if king_slayer?
    badges << { emoji: "💀", name: "Upset Special", desc: "Lost to someone 200+ Elo lower" } if upset_special?
    badges << { emoji: "🏆", name: "Top Dog",       desc: "Currently #1 on the leaderboard"} if Portfolio.order(elo_rating: :desc).first&.id == id
    badges
  end

  # ── Helpers ──────────────────────────────────────────────────────────
  def total_matchups
    won_matchups.count + lost_matchups.count
  end

  def win_rate
    return 0.0 if total_matchups.zero?
    won_matchups.count.to_f / total_matchups
  end

  def win_streak
    recent = Matchup.where("winner_portfolio_id = ? OR loser_portfolio_id = ?", id, id)
                    .order(created_at: :desc).limit(20)
    count = 0
    recent.each { |m| m.winner_portfolio_id == id ? count += 1 : break }
    count
  end

  HOT_THRESHOLD     = 3
  ON_FIRE_THRESHOLD = 5

  def heat
    streak = win_streak
    return :on_fire if streak >= ON_FIRE_THRESHOLD
    return :hot     if streak >= HOT_THRESHOLD
    :none
  end

  private

  def normalise_linkedin_url
    return if linkedin_url.blank?
    url = linkedin_url.strip.downcase
    url = "https://#{url}" unless url.start_with?("http")
    url = url.split("?").first.chomp("/")
    self.linkedin_url = url
  end

  def generate_claim_token
    self.claim_token ||= SecureRandom.urlsafe_base64(12)
  end

  def king_slayer?
    won_matchups.joins(:loser_portfolio)
                .where("portfolios.elo_rating >= ?", elo_rating + 200)
                .exists?
  end

  def upset_special?
    lost_matchups.joins(:winner_portfolio)
                 .where("portfolios.elo_rating <= ?", elo_rating - 200)
                 .exists?
  end
end
