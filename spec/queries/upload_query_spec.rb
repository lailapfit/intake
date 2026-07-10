require "rails_helper"

RSpec.describe UploadQuery do
  subject(:result) { described_class.call(params) }

  let!(:older) do
    create(:upload, created_at: 2.days.ago, file_name: "conditions_a.csv", file_type: "conditions")
  end
  let!(:newer) { create(:upload, file_name: "members_b.csv") }

  context "with no params" do
    let(:params) { {} }

    it "returns every upload, newest first" do
      expect(result).to eq [newer, older]
    end
  end

  context "when searching by file name" do
    let(:params) { { q: "conditions" } }

    it { is_expected.to contain_exactly(older) }
  end

  context "when the search term contains LIKE wildcards" do
    let(:params) { { q: "%" } }

    it "treats them literally" do
      expect(result).to be_empty
    end
  end

  context "with an allowlisted sort" do
    let(:params) { { dir: "asc", sort: "file_name" } }

    it "orders by that column" do
      expect(result).to eq [older, newer]
    end
  end

  context "with a non-allowlisted sort" do
    let(:params) { { sort: "file_name;DROP TABLE uploads" } }

    it "falls back to the default order" do
      expect(result).to eq [newer, older]
    end
  end
end
