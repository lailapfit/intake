require "rails_helper"

RSpec.describe Upload, type: :model do
  describe "#loadable?" do
    subject(:upload) { build(:upload, status: status, total_rows: 3, valid_count: valid_count) }

    let(:valid_count) { 3 }

    context "when validated with zero row errors" do
      let(:status) { "validated" }

      it { is_expected.to be_loadable }
    end

    context "when validated with row errors (all-or-nothing)" do
      let(:status) { "validated" }
      let(:valid_count) { 2 }

      it { is_expected.not_to be_loadable }
    end

    context "when failed" do
      let(:status) { "failed" }

      it { is_expected.not_to be_loadable }
    end

    context "when already loaded" do
      let(:status) { "loaded" }

      it { is_expected.not_to be_loadable }
    end
  end
end
