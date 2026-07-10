require "rails_helper"

RSpec.describe "Upload flow", type: :system do
  subject(:upload_the_file) do
    visit root_path
    attach_file "file", csv_file.path, make_visible: true
    click_button "Upload & validate"
  end

  let(:csv_file) do
    Tempfile.new(["members", ".csv"]).tap do |file|
      file.write(csv)
      file.rewind
    end
  end

  it "asks for a file when none is chosen" do
    visit root_path
    click_button "Upload & validate"

    expect(page).to have_content("Choose a file type and a CSV file.")
  end

  context "with a fully valid file" do
    let(:csv) { members_csv(rows: [valid_member_row]) }

    it "loads immediately, reporting counts in the flash" do
      upload_the_file

      expect(page).to have_content("#{File.basename(csv_file.path)} loaded — 1 inserted, 0 updated.")
      expect(page).to have_content(File.basename(csv_file.path)) # now in the files table too
      expect(Member.sole.member_id).to eq "A1B2C3D4"
    end
  end

  context "with a row error" do
    let(:csv) do
      members_csv(rows: [valid_member_row, valid_member_row(id: "B2C3D4E5", phone: "")])
    end

    it "blocks the load, showing the row number and field (all-or-nothing)" do
      upload_the_file

      expect(page).to have_content("1 valid")
      expect(page).to have_content("1 error")
      expect(page).to have_content("Row 3")
      expect(page).to have_content("Phone is required")
      expect(page).to have_content("Upload blocked — fix 1 error, then re-upload")
      expect(page).to have_no_button("Load file") # no dead affordance — the banner is the state
      expect(Member.count).to eq 0
    end
  end

  context "with a row that has the wrong column count" do
    let(:csv) { members_csv(rows: [valid_member_row, "A1B2C3D4,too,short"]) }

    it "reports it as a row error alongside the valid rows" do
      upload_the_file

      expect(page).to have_content("Row 3")
      expect(page).to have_content("Wrong column count — expected 13, found 3")
      expect(page).to have_content("Upload blocked — fix 1 error, then re-upload")
    end
  end

  context "with wrong headers" do
    let(:csv) { members_csv(rows: [valid_member_row]).sub("First Name", "First name") }

    it "fails outright, naming the missing and unexpected headers" do
      upload_the_file

      expect(page).to have_content("Missing header(s): First Name")
      expect(page).to have_content("Unexpected header(s): First name")
      expect(page).to have_content("Upload failed — fix the file, then re-upload")
      expect(page).to have_no_button("Load file")
    end
  end

  context "with a file that is not valid CSV" do
    let(:csv) { %(#{CsvHelpers::MEMBER_HEADERS}\n"unclosed) }

    it "fails outright with the parser's message" do
      upload_the_file

      expect(page).to have_content("File is not valid CSV")
      expect(page).to have_content("Upload failed — fix the file, then re-upload")
      expect(page).to have_no_button("Load file")
    end
  end
end
