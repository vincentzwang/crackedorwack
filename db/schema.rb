# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_28_190745) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "educations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "degree"
    t.string "field_of_study"
    t.integer "graduation_year"
    t.bigint "portfolio_id", null: false
    t.string "school"
    t.datetime "updated_at", null: false
    t.index ["portfolio_id"], name: "index_educations_on_portfolio_id"
  end

  create_table "elo_snapshots", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "elo_rating"
    t.integer "matchup_id"
    t.bigint "portfolio_id", null: false
    t.datetime "updated_at", null: false
    t.index ["portfolio_id"], name: "index_elo_snapshots_on_portfolio_id"
  end

  create_table "matchups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "loser_portfolio_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "voter_id", null: false
    t.bigint "winner_portfolio_id", null: false
    t.index ["loser_portfolio_id"], name: "index_matchups_on_loser_portfolio_id"
    t.index ["voter_id"], name: "index_matchups_on_voter_id"
    t.index ["winner_portfolio_id"], name: "index_matchups_on_winner_portfolio_id"
  end

  create_table "portfolios", force: :cascade do |t|
    t.string "claim_token"
    t.boolean "claimable", default: false, null: false
    t.datetime "created_at", null: false
    t.integer "elo_rating", default: 1200, null: false
    t.string "flex_stat"
    t.text "grindset_quote"
    t.string "linkedin_url"
    t.string "name"
    t.string "program"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["claim_token"], name: "index_portfolios_on_claim_token", unique: true
    t.index ["linkedin_url"], name: "index_portfolios_on_linkedin_url", unique: true, where: "((linkedin_url IS NOT NULL) AND ((linkedin_url)::text <> ''::text))"
    t.index ["user_id"], name: "index_portfolios_on_user_id"
  end

  create_table "roasts", force: :cascade do |t|
    t.string "content", null: false
    t.datetime "created_at", null: false
    t.bigint "portfolio_id", null: false
    t.datetime "updated_at", null: false
    t.index ["portfolio_id"], name: "index_roasts_on_portfolio_id"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "admin", default: false, null: false
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  create_table "work_experiences", force: :cascade do |t|
    t.string "company"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "domain"
    t.integer "end_year"
    t.bigint "portfolio_id", null: false
    t.string "role"
    t.integer "start_year"
    t.datetime "updated_at", null: false
    t.index ["portfolio_id"], name: "index_work_experiences_on_portfolio_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "educations", "portfolios"
  add_foreign_key "elo_snapshots", "portfolios"
  add_foreign_key "matchups", "portfolios", column: "loser_portfolio_id"
  add_foreign_key "matchups", "portfolios", column: "winner_portfolio_id"
  add_foreign_key "matchups", "users", column: "voter_id"
  add_foreign_key "portfolios", "users"
  add_foreign_key "roasts", "portfolios"
  add_foreign_key "work_experiences", "portfolios"
end
