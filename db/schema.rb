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

ActiveRecord::Schema[8.1].define(version: 2026_07_10_090000) do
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

  create_table "conditions", force: :cascade do |t|
    t.boolean "active", default: false, null: false
    t.string "code"
    t.datetime "created_at", null: false
    t.string "diagnosis"
    t.string "member_id"
    t.datetime "updated_at", null: false
    t.integer "upload_id", null: false
    t.index ["member_id", "code"], name: "index_conditions_on_member_id_and_code", unique: true
    t.index ["member_id"], name: "index_conditions_on_member_id"
    t.index ["upload_id"], name: "index_conditions_on_upload_id"
  end

  create_table "medications", force: :cascade do |t|
    t.string "code"
    t.datetime "created_at", null: false
    t.string "dosage"
    t.string "frequency"
    t.string "medication"
    t.string "member_id"
    t.string "route"
    t.datetime "updated_at", null: false
    t.integer "upload_id", null: false
    t.index ["member_id", "code"], name: "index_medications_on_member_id_and_code", unique: true
    t.index ["member_id"], name: "index_medications_on_member_id"
    t.index ["upload_id"], name: "index_medications_on_upload_id"
  end

  create_table "members", force: :cascade do |t|
    t.string "address1"
    t.string "address2"
    t.string "city"
    t.datetime "created_at", null: false
    t.date "dob"
    t.string "email"
    t.string "first_name"
    t.string "gender"
    t.string "language"
    t.string "last_name"
    t.string "member_id"
    t.string "phone"
    t.string "state"
    t.datetime "updated_at", null: false
    t.integer "upload_id", null: false
    t.string "zip"
    t.index ["dob", "first_name", "gender", "last_name"], name: "index_members_on_dob_and_first_name_and_gender_and_last_name"
    t.index ["member_id"], name: "index_members_on_member_id", unique: true
    t.index ["state"], name: "index_members_on_state"
    t.index ["updated_at"], name: "index_members_on_updated_at"
    t.index ["upload_id"], name: "index_members_on_upload_id"
  end

  create_table "uploads", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.json "error_report"
    t.string "file_name"
    t.string "file_type"
    t.integer "inserted_count"
    t.string "status"
    t.integer "total_rows"
    t.datetime "updated_at", null: false
    t.integer "updated_count"
    t.integer "valid_count"
    t.index ["created_at"], name: "index_uploads_on_created_at"
    t.index ["file_name"], name: "index_uploads_on_file_name"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "conditions", "uploads"
  add_foreign_key "medications", "uploads"
  add_foreign_key "members", "uploads"
end
