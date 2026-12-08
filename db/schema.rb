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

ActiveRecord::Schema[8.1].define(version: 2026_12_08_165736) do
  create_table "daily_logs", force: :cascade do |t|
    t.date "date", null: false
    t.integer "hens_count", null: false
    t.integer "grams_per_hen", null: false
    t.decimal "feed_kg_override", precision: 8, scale: 3
    t.decimal "price_per_kg", precision: 10, scale: 2, null: false
    t.boolean "water_ok", default: false, null: false
    t.integer "eggs_morning"
    t.integer "eggs_afternoon"
    t.text "notes"
    t.datetime "closed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["date"], name: "index_daily_logs_on_date", unique: true
  end

  create_table "items", force: :cascade do |t|
    t.string "name", null: false
    t.string "kind", null: false
    t.integer "frequency_days"
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["kind", "position"], name: "index_items_on_kind_and_position"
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
    t.integer "hens_count", default: 0, null: false
    t.integer "grams_per_hen", default: 110, null: false
    t.decimal "price_per_kg", precision: 10, scale: 2, default: "0.0", null: false
    t.integer "eggs_per_tray", default: 30, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "ticks", force: :cascade do |t|
    t.integer "daily_log_id", null: false
    t.integer "item_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["daily_log_id", "item_id"], name: "index_ticks_on_daily_log_id_and_item_id", unique: true
    t.index ["daily_log_id"], name: "index_ticks_on_daily_log_id"
    t.index ["item_id"], name: "index_ticks_on_item_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "sessions", "users"
  add_foreign_key "ticks", "daily_logs"
  add_foreign_key "ticks", "items"
end
