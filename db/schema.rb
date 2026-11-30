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

ActiveRecord::Schema[8.1].define(version: 2026_11_29_174004) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "chats", force: :cascade do |t|
    t.string "title"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.string "token"
    t.string "plan_status", default: "none", null: false
    t.boolean "adapting", default: false, null: false
    t.index ["token"], name: "index_chats_on_token", unique: true
    t.index ["user_id"], name: "index_chats_on_user_id"
  end

  create_table "check_ins", force: :cascade do |t|
    t.bigint "plan_id", null: false
    t.string "feeling", null: false
    t.integer "minutes"
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["plan_id"], name: "index_check_ins_on_plan_id"
  end

  create_table "messages", force: :cascade do |t|
    t.text "content"
    t.string "role"
    t.bigint "chat_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "status", default: "done", null: false
    t.index ["chat_id"], name: "index_messages_on_chat_id"
  end

  create_table "plans", force: :cascade do |t|
    t.bigint "chat_id", null: false
    t.integer "version", default: 1, null: false
    t.jsonb "data", default: {}, null: false
    t.text "changes_summary"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_id", "version"], name: "index_plans_on_chat_id_and_version", unique: true
    t.index ["chat_id"], name: "index_plans_on_chat_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "chats", "users"
  add_foreign_key "check_ins", "plans"
  add_foreign_key "messages", "chats"
  add_foreign_key "plans", "chats"
  add_foreign_key "sessions", "users"
end
