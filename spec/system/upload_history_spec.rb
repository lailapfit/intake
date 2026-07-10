require "rails_helper"

RSpec.describe "Upload history", type: :system do
  let!(:loaded_upload) do
    create(:upload, file_name: "members_week1.csv", inserted_count: 3, status: "loaded",
                    total_rows: 3, updated_count: 0, valid_count: 3)
  end
  let!(:blocked_upload) do
    create(:upload, error_report: { "rows" => [{ "messages" => ["Phone is required"], "row" => 2 }] },
                    file_name: "members_week2.csv", status: "validated", total_rows: 2,
                    valid_count: 1)
  end

  before { visit root_path }

  it "sorts by column" do
    # default: newest first
    expect(page.body.index("members_week2.csv")).to be < page.body.index("members_week1.csv")

    click_link "File Name"

    expect(page).to have_link("File Name ▲")
    expect(page.body.index("members_week1.csv")).to be < page.body.index("members_week2.csv")
  end

  it "searches by file name (debounced)" do
    fill_in "Search files", with: "week1"

    expect(page).to have_no_content("members_week2.csv")
    expect(page).to have_content("members_week1.csv")
  end

  it "opens the persisted error log of a past upload" do
    click_link "members_week2.csv"

    expect(page).to have_content("Row 2")
    expect(page).to have_content("Phone is required")
    expect(page).to have_content("Upload blocked — fix 1 error, then re-upload")
  end
end
