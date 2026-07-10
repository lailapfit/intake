class MembersController < ApplicationController
  before_action :set_member, only: [:show]

  def index
    @pagy, @members = pagy(MemberQuery.call(params))
    @states = Member::US_STATES
  end

  def show
  end

  private

  def set_member
    @member = Member.find(params[:id])
  end
end
