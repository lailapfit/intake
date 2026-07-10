require "rails_helper"

RSpec.describe "Members", type: :request do
  describe "GET /members" do
    let!(:ana) { create(:member, first_name: "Ana", last_name: "Alvarez", state: "TX") }
    let!(:bob) { create(:member, first_name: "Bob", last_name: "Baker", state: "CA") }

    context "when searching by name" do
      before { get members_path(q: "alvar") }

      it "returns only matching members" do
        expect(response.body).to include("Ana")
        expect(response.body).not_to include("Bob")
      end
    end

    context "when the search param is not a string" do
      before { get members_path(q: ["alvar"]) }

      it "applies no filter instead of crashing" do
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Ana").and include("Bob")
      end
    end

    context "when filtering by state" do
      before { get members_path(state: "CA") }

      it "returns only members in that state" do
        expect(response.body).to include("Bob")
        expect(response.body).not_to include("Ana")
      end
    end

    context "when filtering by loaded-since" do
      let!(:ana) do
        create(:member, first_name: "Ana", last_name: "Alvarez",
                        updated_at: Time.zone.parse("2026-07-09 09:00"))
      end
      let!(:bob) do
        create(:member, first_name: "Bob", last_name: "Baker",
                        updated_at: Time.zone.parse("2026-07-09 21:00"))
      end

      before { get members_path(loaded: "2026-07-09T12:00") }

      it "keeps only members loaded after the cutoff (time granularity)" do
        expect(response.body).to include("Bob")
        expect(response.body).not_to include("Ana")
      end
    end

    context "when the loaded-since value is unparseable" do
      before { get members_path(loaded: "garbage") }

      it "applies no filter" do
        expect(response.body).to include("Ana").and include("Bob")
      end
    end

    context "when sorting by an allowlisted column" do
      before { get members_path(dir: "asc", sort: "first_name") }

      it "orders the rows" do
        expect(response.body.index("Ana")).to be < response.body.index("Bob")
      end
    end

    context "when the sort param is not allowlisted" do
      before { get members_path(sort: "member_id;DROP TABLE members") }

      it "falls back to the default sort" do
        expect(response).to have_http_status(:ok)
        expect(Member.count).to eq 2
      end
    end
  end

end
