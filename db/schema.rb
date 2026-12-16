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

ActiveRecord::Schema[8.1].define(version: 2026_12_16_172200) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "author_memberships", force: :cascade do |t|
    t.bigint "author_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_id", "user_id"], name: "index_author_memberships_on_author_id_and_user_id", unique: true
    t.index ["author_id"], name: "index_author_memberships_on_author_id"
    t.index ["user_id"], name: "index_author_memberships_on_user_id"
  end

  create_table "authors", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.text "bio"
    t.text "voice_guide"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_authors_on_slug", unique: true
  end

  create_table "exchange_rates", force: :cascade do |t|
    t.bigint "trip_id", null: false
    t.date "rate_on", null: false
    t.string "base_currency", null: false
    t.string "quote_currency", null: false
    t.decimal "rate", precision: 18, scale: 6, null: false
    t.string "kind", default: "official", null: false
    t.boolean "reference_only", default: false, null: false
    t.string "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["trip_id", "base_currency", "quote_currency", "rate_on"], name: "idx_on_trip_id_base_currency_quote_currency_rate_on_d129d437b7"
    t.index ["trip_id"], name: "index_exchange_rates_on_trip_id"
  end

  create_table "itinerary_days", force: :cascade do |t|
    t.bigint "trip_id", null: false
    t.integer "position", null: false
    t.date "date"
    t.string "title"
    t.bigint "overnight_place_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["overnight_place_id"], name: "index_itinerary_days_on_overnight_place_id"
    t.index ["trip_id", "position"], name: "index_itinerary_days_on_trip_id_and_position", unique: true
    t.index ["trip_id"], name: "index_itinerary_days_on_trip_id"
  end

  create_table "photos", force: :cascade do |t|
    t.bigint "trip_id"
    t.bigint "place_id"
    t.string "caption"
    t.string "alt_text"
    t.string "credit"
    t.date "taken_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["place_id"], name: "index_photos_on_place_id"
    t.index ["trip_id"], name: "index_photos_on_trip_id"
  end

  create_table "places", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "kind", default: "spot", null: false
    t.bigint "parent_id"
    t.string "category"
    t.decimal "latitude", precision: 10, scale: 7
    t.decimal "longitude", precision: 10, scale: 7
    t.string "maps_url"
    t.string "address"
    t.integer "altitude_m"
    t.text "access_notes"
    t.string "vehicle"
    t.text "hours_text"
    t.string "admission", default: "unknown", null: false
    t.string "payment_notes"
    t.string "website"
    t.string "instagram"
    t.string "phone"
    t.date "info_checked_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_id", "slug"], name: "index_places_on_parent_id_and_slug", unique: true
    t.index ["parent_id"], name: "index_places_on_parent_id"
  end

  create_table "post_stats", force: :cascade do |t|
    t.bigint "post_id", null: false
    t.date "stat_on", null: false
    t.integer "views", default: 0, null: false
    t.integer "visitors", default: 0, null: false
    t.jsonb "referrers", default: {}, null: false
    t.index ["post_id", "stat_on"], name: "index_post_stats_on_post_id_and_stat_on", unique: true
    t.index ["post_id"], name: "index_post_stats_on_post_id"
  end

  create_table "post_tags", force: :cascade do |t|
    t.bigint "post_id", null: false
    t.bigint "tag_id", null: false
    t.index ["post_id", "tag_id"], name: "index_post_tags_on_post_id_and_tag_id", unique: true
    t.index ["post_id"], name: "index_post_tags_on_post_id"
    t.index ["tag_id"], name: "index_post_tags_on_tag_id"
  end

  create_table "posts", force: :cascade do |t|
    t.bigint "author_id", null: false
    t.bigint "created_by_id", null: false
    t.bigint "trip_id"
    t.string "kind", default: "story", null: false
    t.string "title", null: false
    t.string "slug", null: false
    t.text "excerpt"
    t.string "status", default: "draft", null: false
    t.datetime "published_at"
    t.string "origin", default: "panel", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_id"], name: "index_posts_on_author_id"
    t.index ["created_by_id"], name: "index_posts_on_created_by_id"
    t.index ["slug"], name: "index_posts_on_slug", unique: true
    t.index ["status", "published_at"], name: "index_posts_on_status_and_published_at"
    t.index ["trip_id"], name: "index_posts_on_trip_id"
  end

  create_table "prices", force: :cascade do |t|
    t.bigint "place_id"
    t.bigint "trip_id"
    t.bigint "stop_id"
    t.string "label", null: false
    t.bigint "amount_cents", null: false
    t.string "currency", null: false
    t.string "unit", default: "per_person", null: false
    t.boolean "approximate", default: false, null: false
    t.date "observed_on", null: false
    t.string "source", default: "paid", null: false
    t.string "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["place_id"], name: "index_prices_on_place_id"
    t.index ["stop_id"], name: "index_prices_on_stop_id"
    t.index ["trip_id"], name: "index_prices_on_trip_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "stops", force: :cascade do |t|
    t.bigint "itinerary_day_id", null: false
    t.integer "position", null: false
    t.string "kind", default: "visit", null: false
    t.string "outcome", default: "done", null: false
    t.bigint "place_id"
    t.string "name", null: false
    t.time "time"
    t.integer "distance_km"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["itinerary_day_id"], name: "index_stops_on_itinerary_day_id"
    t.index ["place_id"], name: "index_stops_on_place_id"
  end

  create_table "tags", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_tags_on_slug", unique: true
  end

  create_table "tips", force: :cascade do |t|
    t.string "kind", default: "tip", null: false
    t.text "body", null: false
    t.bigint "place_id"
    t.bigint "post_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["place_id"], name: "index_tips_on_place_id"
    t.index ["post_id"], name: "index_tips_on_post_id"
  end

  create_table "trips", force: :cascade do |t|
    t.string "title", null: false
    t.string "slug", null: false
    t.text "summary"
    t.date "starts_on"
    t.date "ends_on"
    t.bigint "origin_place_id"
    t.string "transport_mode"
    t.string "occasion"
    t.string "party"
    t.integer "party_size"
    t.string "main_currency", default: "BRL", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["origin_place_id"], name: "index_trips_on_origin_place_id"
    t.index ["slug"], name: "index_trips_on_slug", unique: true
  end

  create_table "useful_clicks", force: :cascade do |t|
    t.bigint "post_id", null: false
    t.bigint "place_id"
    t.date "click_on", null: false
    t.string "kind", null: false
    t.integer "clicks", default: 0, null: false
    t.index ["place_id"], name: "index_useful_clicks_on_place_id"
    t.index ["post_id", "place_id", "click_on", "kind"], name: "index_useful_clicks_unique_day", unique: true
    t.index ["post_id"], name: "index_useful_clicks_on_post_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.string "name", null: false
    t.string "role", default: "author", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "author_memberships", "authors"
  add_foreign_key "author_memberships", "users"
  add_foreign_key "exchange_rates", "trips"
  add_foreign_key "itinerary_days", "places", column: "overnight_place_id"
  add_foreign_key "itinerary_days", "trips"
  add_foreign_key "photos", "places"
  add_foreign_key "photos", "trips"
  add_foreign_key "places", "places", column: "parent_id"
  add_foreign_key "post_stats", "posts"
  add_foreign_key "post_tags", "posts"
  add_foreign_key "post_tags", "tags"
  add_foreign_key "posts", "authors"
  add_foreign_key "posts", "trips"
  add_foreign_key "posts", "users", column: "created_by_id"
  add_foreign_key "prices", "places"
  add_foreign_key "prices", "stops"
  add_foreign_key "prices", "trips"
  add_foreign_key "sessions", "users"
  add_foreign_key "stops", "itinerary_days"
  add_foreign_key "stops", "places"
  add_foreign_key "tips", "places"
  add_foreign_key "tips", "posts"
  add_foreign_key "trips", "places", column: "origin_place_id"
  add_foreign_key "useful_clicks", "places"
  add_foreign_key "useful_clicks", "posts"
end
