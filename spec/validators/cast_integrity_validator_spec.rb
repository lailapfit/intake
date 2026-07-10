require "rails_helper"

# Hosted on MemberRow: the validator only means something on a typed ActiveModel host
# with a raw-value accessor, and the row classes are its only production hosts.
RSpec.describe CastIntegrityValidator do
  subject(:row) { Ingest::Rows::MemberRow.new(dob: input) }

  before { row.valid? }

  context "with a blank raw value" do
    let(:input) { "   " }

    it "adds nothing — blank is the presence validator's problem" do
      expect(row.errors[:dob]).to contain_exactly("is required")
    end
  end

  context "with a raw value that casts cleanly" do
    let(:input) { "1980-01-02" }

    it "adds nothing" do
      expect(row.errors[:dob]).to be_empty
    end
  end

  context "with a raw value the type cannot cast" do
    let(:input) { "banana" }

    it "reports invalid, echoing the hint and the offending value" do
      expect(row.errors[:dob].sole)
        .to eq 'is invalid (expected YYYY-MM-DD or MM/DD/YYYY): got "banana"'
    end
  end

  context "with an unparseable value longer than 30 characters" do
    let(:input) { "not-a-date-#{"x" * 40}" }

    it "truncates the echoed value" do
      expect(row.errors[:dob].sole).to include("...")
      expect(row.errors[:dob].sole).not_to include("x" * 20)
    end
  end
end
