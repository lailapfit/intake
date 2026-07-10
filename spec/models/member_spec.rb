require "rails_helper"

RSpec.describe Member, type: :model do
  describe "format validations" do
    subject(:member) { build(:member, attribute => value) }

    {
      email: { invalid: %w[not-an-email @nope], valid: ["", "a@b.com"] },
      member_id: { invalid: ["ABC123", "ABCD12345", "ABCD 123"], valid: %w[ABCD1234 abcd1234] },
      phone: { invalid: %w[5125550100 512-555-010 512.555.0100], valid: %w[512-555-0100] },
      state: { invalid: %w[Texas T2], valid: %w[TX tx] }, # "tx" normalizes to "TX"
      zip: { invalid: %w[787 787011 7870a], valid: %w[78701] }
    }.each do |checked_attribute, cases|
      context "for #{checked_attribute}" do
        let(:attribute) { checked_attribute }

        cases[:valid].each do |accepted|
          context "with #{accepted.inspect}" do
            let(:value) { accepted }

            it "is accepted" do
              member.valid?
              expect(member.errors[attribute]).to be_empty
            end
          end
        end

        cases[:invalid].each do |rejected|
          context "with #{rejected.inspect}" do
            let(:value) { rejected }

            it "is rejected" do
              expect(member).not_to be_valid
              expect(member.errors[attribute]).to be_present
            end
          end
        end
      end
    end
  end

  describe ".dedup_candidates" do
    subject(:candidates) { described_class.dedup_candidates(dobs: dobs, member_ids: member_ids) }

    let!(:reachable_by_id) { create(:member, dob: Date.new(1990, 6, 1), member_id: "AAAA1111") }
    let!(:reachable_by_dob) { create(:member, dob: Date.new(1980, 1, 2), member_id: "BBBB2222") }
    let!(:unreachable) { create(:member, dob: Date.new(1975, 9, 9), member_id: "CCCC3333") }

    let(:dobs) { [Date.new(1980, 1, 2)] }
    let(:member_ids) { ["AAAA1111"] }

    it "returns members reachable by either dedup key" do
      expect(candidates).to contain_exactly(reachable_by_dob, reachable_by_id)
    end

    context "with no matching keys" do
      let(:dobs) { [Date.new(2000, 1, 1)] }
      let(:member_ids) { ["ZZZZ9999"] }

      it { is_expected.to be_empty }
    end
  end

  describe ".identity_key" do
    subject(:identity_key) do
      described_class.identity_key(dob: Date.new(1980, 1, 2), first_name: " Jane ", gender: "F",
                                   last_name: "DOE")
    end

    it "normalizes name case and whitespace" do
      expect(identity_key).to eq described_class.identity_key(dob: Date.new(1980, 1, 2),
                                                              first_name: "jane", gender: "F",
                                                              last_name: "doe")
    end
  end
end
