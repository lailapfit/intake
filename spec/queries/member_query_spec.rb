require "rails_helper"

RSpec.describe MemberQuery do
  subject(:result) { described_class.call(params) }

  let!(:ana) do
    create(:member, dob: Date.new(1980, 1, 2), first_name: "Ana", gender: "F", state: "TX",
                    updated_at: 10.hours.ago)
  end
  let!(:bob) do
    create(:member, dob: Date.new(1972, 11, 30), first_name: "Bob", gender: "M", state: "CA",
                    updated_at: 1.hour.ago)
  end

  context "with no params" do
    let(:params) { {} }

    it "returns everyone, newest loaded first" do
      expect(result).to eq [bob, ana]
    end
  end

  context "when searching by name fragment" do
    let(:params) { { q: "an" } }

    it { is_expected.to contain_exactly(ana) }
  end

  context "when searching by Member ID" do
    let(:params) { { q: bob.member_id } }

    it { is_expected.to contain_exactly(bob) }
  end

  context "when filtering by gender" do
    let(:params) { { gender: "M" } }

    it { is_expected.to contain_exactly(bob) }
  end

  context "when filtering by date of birth" do
    let(:params) { { dob: "1980-01-02" } }

    it { is_expected.to contain_exactly(ana) }
  end

  context "when filtering by state" do
    let(:params) { { state: "TX" } }

    it { is_expected.to contain_exactly(ana) }
  end

  context "when filtering by loaded-since" do
    let(:params) { { loaded: 5.hours.ago.iso8601 } }

    it { is_expected.to contain_exactly(bob) }
  end

  context "when search and filters combine" do
    let(:params) { { gender: "F", q: "an", state: "CA" } }

    it { is_expected.to be_empty }
  end

  context "with an allowlisted sort" do
    let(:params) { { dir: "asc", sort: "first_name" } }

    it "orders by that column" do
      expect(result).to eq [ana, bob]
    end
  end

  context "with a non-allowlisted sort" do
    let(:params) { { sort: "member_id;DROP TABLE members" } }

    it "falls back to the default order" do
      expect(result).to eq [bob, ana]
    end
  end

  context "with an invalid direction" do
    let(:params) { { dir: "sideways", sort: "first_name" } }

    it "falls back to descending" do
      expect(result).to eq [bob, ana]
    end
  end
end
