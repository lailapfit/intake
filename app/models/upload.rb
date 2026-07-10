class Upload < ApplicationRecord
  # derived from the ingest schema so the allowlist can't drift from what's loadable
  FILE_TYPES = Ingest::FileSchema::SCHEMAS.keys.freeze

  # failed: fatal/structural errors; loaded: committed; validated: report persisted, load blocked by errors.
  # scopes: false — an Upload.loaded scope would collide with ActiveRecord::Relation#loaded
  enum :status, { failed: "failed", loaded: "loaded", validated: "validated" }, scopes: false

  has_one_attached :file

  validates :file_name, presence: true
  validates :file_type, inclusion: { in: FILE_TYPES }

  searches_by :file_name

  def error_count
    total_rows.to_i - valid_count.to_i
  end

  # all-or-nothing: loadable only when every row validated
  def loadable?
    validated? && valid_count == total_rows
  end

  def records_count
    loaded? ? inserted_count.to_i + updated_count.to_i : total_rows
  end
end
