require "rails_helper"

RSpec.describe Medication, type: :model do
  describe "NDC code validation (hyphenated 5-4-2)" do
    subject(:medication) { build(:medication, code: code) }

    context "when the code is well-formed" do
      let(:code) { "0093-1048-01" }

      it { is_expected.to be_valid }
    end

    context "when the code lacks hyphens" do
      let(:code) { "0093104801" }

      it { is_expected.not_to be_valid }
    end

    context "when the code is not a code at all" do
      let(:code) { "banana" }

      it { is_expected.not_to be_valid }
    end
  end
end
