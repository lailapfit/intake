require "rails_helper"

RSpec.describe "Member edit", type: :system do
  let!(:member) { create(:member, first_name: "Ana", phone: "512-555-0100") }

  it "edits a member from the Data view" do
    visit members_path

    find("td", text: "Ana").click
    click_link "Edit"

    fill_in "Phone", with: "512-555-0199"
    click_button "Save changes"

    expect(page).to have_content("Member updated.")
    expect(page).to have_content("512-555-0199")
    expect(member.reload.phone).to eq "512-555-0199"
  end

  it "shows validation errors and keeps the record unchanged" do
    visit edit_member_path(member)

    fill_in "Phone", with: "nope"
    click_button "Save changes"

    expect(page).to have_content("Phone must be xxx-xxx-xxxx")
    expect(member.reload.phone).to eq "512-555-0100"
  end
end
