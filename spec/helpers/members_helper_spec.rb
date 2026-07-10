require "rails_helper"

RSpec.describe MembersHelper, type: :helper do
  describe "#formatted_address" do
    subject(:address) { helper.formatted_address(member) }

    context "with a second address line" do
      let(:member) do
        build(:member, address1: "220 Cedar Ave", address2: "Apt 4B", city: "Oakland",
                       state: "CA", zip: "94607")
      end

      it { is_expected.to eq "220 Cedar Ave Apt 4B, Oakland, CA 94607" }
    end

    context "without a second address line" do
      let(:member) { build(:member) }

      it { is_expected.to eq "1 Main St, Austin, TX 78701" }
    end
  end
end
