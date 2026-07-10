# @param params [ActionController::Parameters, Hash] :dir, :q, :sort — all optional;
#   sort/dir fall back to allowlisted defaults
class UploadQuery < ApplicationQuery
  DEFAULT_COLUMN = "created_at".freeze
  DEFAULT_DIRECTION = "desc".freeze
  SORTABLE = %w[created_at file_name file_type status].freeze

  private

  def base_scope
    Upload.all
  end
end
