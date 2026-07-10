require "rails_helper"

RSpec.describe Ingest::Validator do
  subject(:result) { described_class.call(file_type: "members", headers: headers, rows: rows) }

  let(:headers) { CsvHelpers::MEMBER_HEADERS.split(",") }
  let(:rows) { [] }

  context "with a missing and an unexpected header" do
    let(:headers) { (super() - ["Zip"]) + ["Zipcode"] }

    it "names both" do
      expect(result.structural_errors)
        .to contain_exactly(a_string_matching(/Missing header\(s\): Zip/),
                            a_string_matching(/Unexpected header\(s\): Zipcode/))
    end
  end

  context "with a duplicated header" do
    let(:headers) { super() + ["Email"] }
    let(:rows) { [(valid_member_row + ",second@example.com").split(",", -1)] }

    it "fails structurally instead of silently dropping the duplicate column" do
      expect(result.structural_errors).to contain_exactly(a_string_matching(/Duplicate header\(s\): Email/))
      expect(result.records).to be_empty
    end
  end

  context "with headers in a different order" do
    let(:headers) { super().reverse }
    let(:rows) { [valid_member_row.split(",", -1).reverse] }

    it "matches by name, not position" do
      expect(result.valid?).to be true
      expect(result.records.sole).to include(first_name: "Jane", state: "TX")
    end
  end

  context "with a row that has too few columns" do
    let(:rows) { [valid_member_row.split(",", -1), %w[too short]] }

    it "reports wrong column count with the file line number" do
      expect(result.row_errors.sole).to eq(messages: ["Wrong column count — expected 13, found 2"],
                                           row: 3)
    end
  end

  context "with a required cell holding only a non-breaking space" do
    let(:rows) { [valid_member_row(first: "\u00A0").split(",", -1)] }

    it "reports 'is required' — Unicode whitespace counts as blank" do
      expect(result.row_errors.sole[:messages]).to contain_exactly("First Name is required")
    end
  end

  context "with several problems on one row" do
    let(:rows) { [valid_member_row(id: "BAD", phone: "").split(",", -1)] }

    it "collects every error, keyed to CSV header names" do
      messages = result.row_errors.sole[:messages]
      expect(messages).to include("Phone is required")
      expect(messages).to include(a_string_matching(/Member ID is invalid.*BAD/))
    end
  end
end
