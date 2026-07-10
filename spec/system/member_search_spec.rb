require "rails_helper"

RSpec.describe "Member search", type: :system do
  let!(:ana) do
    create(:member, dob: Date.new(1980, 1, 2), first_name: "Ana", gender: "F", state: "TX",
                    updated_at: 10.hours.ago)
  end
  let!(:bob) do
    create(:member, dob: Date.new(1972, 11, 30), first_name: "Bob", gender: "M", state: "CA",
                    updated_at: 1.hour.ago)
  end
  let!(:condition) { create(:condition, member_id: ana.member_id) }
  let!(:medication) { create(:medication, member_id: ana.member_id) }

  before { visit members_path }

  it "searches by name and by Member ID (debounced)" do
    fill_in "Search by Member ID or name", with: "Ana"

    expect(page).to have_no_content("Bob")
    expect(page).to have_content("Ana")

    fill_in "Search by Member ID or name", with: bob.member_id

    expect(page).to have_no_content("Ana")
    expect(page).to have_content("Bob")
  end

  it "filters by gender" do
    select "M", from: "Gender"

    expect(page).to have_no_content("Ana")
    expect(page).to have_content("Bob")
  end

  it "filters by date of birth" do
    fill_in "Date of Birth", with: ana.dob

    expect(page).to have_no_content("Bob")
    expect(page).to have_content("Ana")
  end

  it "filters by state, and Clear filters resets" do
    select "TX", from: "State"

    expect(page).to have_no_content("Bob")
    expect(page).to have_content("Ana")

    click_link "Clear filters"

    expect(page).to have_content("Ana")
    expect(page).to have_content("Bob")
  end

  it "filters by loaded-since with time granularity" do
    fill_in "Loaded since", with: 5.hours.ago

    expect(page).to have_no_content("Ana")
    expect(page).to have_content("Bob")
  end

  it "opens a member's detail with conditions and medications" do
    # rows are click-anywhere (rowlink) — click a plain text cell
    find("td", text: "Ana").click

    expect(page).to have_content("Type 2 diabetes")
    expect(page).to have_content("Metformin")
  end
end
