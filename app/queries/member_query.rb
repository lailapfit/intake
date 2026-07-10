# @param params [ActionController::Parameters, Hash] :dir, :dob, :gender, :loaded,
#   :q, :sort, :state — all optional; sort/dir fall back to allowlisted defaults
class MemberQuery < ApplicationQuery
  DEFAULT_COLUMN = "updated_at".freeze
  DEFAULT_DIRECTION = "desc".freeze
  SORTABLE = %w[dob first_name gender last_name member_id updated_at].freeze

  private

  def base_scope
    Member.all
  end

  def filter(scope)
    scope.born_on(@params[:dob]).in_state(@params[:state])
         .loaded_since(@params[:loaded]).with_gender(@params[:gender])
  end
end
