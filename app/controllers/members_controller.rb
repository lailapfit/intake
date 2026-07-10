class MembersController < ApplicationController
  before_action :set_member, only: [:show, :edit, :update]

  def index
    @pagy, @members = pagy(MemberQuery.call(params))
    @states = Member::US_STATES
  end

  def show
  end

  def edit
  end

  def update
    if @member.update(member_params)
      redirect_to member_path(@member), notice: "Member updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_member
    @member = Member.find(params[:id])
  end

  # member_id is not editable: conditions/medications join on the business ID,
  # so changing it here would silently orphan them
  def member_params
    params.expect(member: [:address1, :address2, :city, :dob, :email, :first_name, :gender,
                           :language, :last_name, :phone, :state, :zip])
  end
end
