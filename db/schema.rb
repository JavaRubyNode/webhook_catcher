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

ActiveRecord::Schema[8.1].define(version: 2026_12_10_173736) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "endpoints", force: :cascade do |t|
    t.string "token", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token"], name: "index_endpoints_on_token", unique: true
  end

  create_table "webhook_requests", force: :cascade do |t|
    t.bigint "endpoint_id", null: false
    t.string "http_method", null: false
    t.jsonb "headers", default: {}, null: false
    t.jsonb "body", default: {}, null: false
    t.string "content_type"
    t.string "source_ip"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["body"], name: "index_webhook_requests_on_body", using: :gin
    t.index ["endpoint_id", "created_at"], name: "index_webhook_requests_on_endpoint_id_and_created_at", order: { created_at: :desc }
  end

  add_foreign_key "webhook_requests", "endpoints"
end
