require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  describe "#nav_tab" do
    subject(:tab) { helper.nav_tab(label: "Files", path: "/") }

    it "renders the tab as a link" do
      expect(tab).to have_link("Files", href: "/")
    end
  end

  describe "#short_timestamp" do
    subject(:timestamp) { helper.short_timestamp(Time.zone.local(2026, 7, 9, 21, 15)) }

    it { is_expected.to eq "Jul 9, 2026 · 9:15 PM" }
  end
end
