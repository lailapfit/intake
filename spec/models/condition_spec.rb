require "rails_helper"

RSpec.describe Condition, type: :model do
  describe "ICD-10 code validation" do
    subject(:condition) { build(:condition, code: code) }

    context "when the code is well-formed" do
      let(:code) { "E11.9" }

      it { is_expected.to be_valid }
    end

    context "when the code lacks its letter prefix" do
      let(:code) { "11.9" }

      it { is_expected.not_to be_valid }
    end

    context "when the code is not a code at all" do
      let(:code) { "banana" }

      it { is_expected.not_to be_valid }
    end
  end
end
