require "rails_helper"

RSpec.describe Ingest::Rows::MemberRow do
  subject(:row) { described_class.new(attributes) }

  before { row.valid? }

  context "with a present but unparseable date" do
    let(:attributes) { { dob: "banana" } }

    it "reports 'is invalid', not 'is required'" do
      expect(row.errors[:dob].sole).to match(/is invalid.*banana/)
      expect(row.errors[:dob].sole).not_to include("required")
    end
  end

  context "with a blank required field" do
    let(:attributes) { { dob: "" } }

    it "reports 'is required'" do
      expect(row.errors[:dob].sole).to eq "is required"
    end
  end

  context "with lowercase gender and state" do
    let(:attributes) { { gender: "f", state: "tx" } }

    it "upcases before format validation" do
      expect(row.errors[:gender]).to be_empty
      expect(row.errors[:state]).to be_empty
      expect(row.gender).to eq "F"
    end
  end
end
