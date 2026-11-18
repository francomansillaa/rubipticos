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

ActiveRecord::Schema[8.1].define(version: 2026_11_12_211206) do
  create_table "attempts", force: :cascade do |t|
    t.integer "game_id", null: false
    t.string "guess", null: false
    t.boolean "correct", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id"], name: "index_attempts_on_game_id"
  end

  create_table "blocked_names", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name_key", null: false
    t.index ["name_key"], name: "index_blocked_names_on_name_key", unique: true
  end

  create_table "cryptic_type_scores", force: :cascade do |t|
    t.string "cryptic_type", null: false
    t.integer "points", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cryptic_type"], name: "index_cryptic_type_scores_on_cryptic_type", unique: true
    t.check_constraint "points >= 10 AND points <= 1000", name: "cryptic_type_scores_points_range"
  end

  create_table "cryptics", force: :cascade do |t|
    t.string "source_id", null: false
    t.text "statement", null: false
    t.string "enumeration", null: false
    t.string "answer", null: false
    t.json "definitions", default: [], null: false
    t.json "indicators", default: [], null: false
    t.json "material", default: [], null: false
    t.string "cryptic_type", null: false
    t.string "difficulty", null: false
    t.text "hint"
    t.text "explanation"
    t.string "author"
    t.boolean "active", default: true, null: false
    t.boolean "daily_eligible", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source_id"], name: "index_cryptics_on_source_id", unique: true
    t.check_constraint "cryptic_type IN ('anagrama', 'oculta', 'charada', 'contenedor', 'inversion', 'supresion', 'homofono', 'doble_definicion', 'iniciales', 'finales', 'sustitucion', 'simbolos', 'combinada')", name: "cryptics_cryptic_type_values"
    t.check_constraint "difficulty IN ('facil', 'medio', 'avanzado')", name: "cryptics_difficulty_values"
  end

  create_table "difficulty_settings", force: :cascade do |t|
    t.string "difficulty", null: false
    t.decimal "multiplier", precision: 5, scale: 2, null: false
    t.integer "reference_seconds", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["difficulty"], name: "index_difficulty_settings_on_difficulty", unique: true
    t.check_constraint "multiplier > 0 AND multiplier <= 5", name: "difficulty_settings_multiplier_range"
  end

  create_table "games", force: :cascade do |t|
    t.integer "player_id", null: false
    t.bigint "cryptic_id", null: false
    t.string "status", default: "pending", null: false
    t.datetime "started_at"
    t.datetime "finished_at"
    t.integer "hints_used", default: 0, null: false
    t.integer "attempts_count", default: 0, null: false
    t.integer "points"
    t.integer "streak_days"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "daily", default: false, null: false
    t.index ["cryptic_id"], name: "index_games_on_cryptic_id"
    t.index ["player_id", "cryptic_id"], name: "index_games_on_player_id_and_cryptic_id", unique: true
    t.index ["player_id", "status", "finished_at"], name: "index_games_on_player_id_and_status_and_finished_at"
    t.index ["player_id"], name: "index_games_on_player_id"
    t.index ["player_id"], name: "index_games_on_player_id_open", unique: true, where: "status IN ('pending', 'in_progress')"
    t.check_constraint "attempts_count BETWEEN 0 AND 5", name: "games_attempts_count_range"
    t.check_constraint "hints_used BETWEEN 0 AND 4", name: "games_hints_used_range"
    t.check_constraint "points IS NULL OR points >= 0", name: "games_points_non_negative"
    t.check_constraint "status IN ('pending', 'in_progress', 'solved', 'surrendered')", name: "games_status_values"
    t.check_constraint "streak_days IS NULL OR streak_days >= 0", name: "games_streak_days_non_negative"
  end

  create_table "players", force: :cascade do |t|
    t.string "token", null: false
    t.string "name", null: false
    t.boolean "blocked", default: false, null: false
    t.integer "current_streak", default: 0, null: false
    t.integer "best_streak", default: 0, null: false
    t.date "last_played_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name_key", null: false
    t.index ["name_key"], name: "index_players_on_name_key", unique: true
    t.index ["token"], name: "index_players_on_token", unique: true
    t.check_constraint "current_streak >= 0 AND best_streak >= 0", name: "players_streaks_non_negative"
    t.check_constraint "length(name) BETWEEN 3 AND 20", name: "players_name_length"
    t.check_constraint "name = trim(name)", name: "players_name_trimmed"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "settings", force: :cascade do |t|
    t.string "source_url", null: false
    t.text "welcome_text"
    t.datetime "leaderboard_reset_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "synchronizations", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "version"
    t.integer "created_count", default: 0, null: false
    t.integer "updated_count", default: 0, null: false
    t.integer "deactivated_count", default: 0, null: false
    t.integer "rejected_count", default: 0, null: false
    t.json "report", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_synchronizations_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role", default: 1, null: false
    t.boolean "active", default: true, null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "attempts", "games"
  add_foreign_key "games", "cryptics"
  add_foreign_key "games", "players"
  add_foreign_key "sessions", "users"
  add_foreign_key "synchronizations", "users"
end
