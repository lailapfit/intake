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

  describe "PATCH /members/:id" do
    let(:member) { create(:member) }

    context "with valid changes" do
      before { patch member_path(member), params: { member: { first_name: "Janet" } } }

      it "updates and redirects to the detail view" do
        expect(response).to redirect_to(member_path(member))
        expect(member.reload.first_name).to eq "Janet"
      end
    end

    context "with a lowercase state" do
      before { patch member_path(member), params: { member: { state: "ny" } } }

      it "upcases it, matching CSV ingest normalization" do
        expect(response).to redirect_to(member_path(member))
        expect(member.reload.state).to eq "NY"
      end
    end

    context "when attempting to change the Member ID" do
      before { patch member_path(member), params: { member: { first_name: "Janet", member_id: "ZZZZ9999" } } }

      it "ignores it — conditions/medications are keyed to the business ID" do
        expect(member.reload.first_name).to eq "Janet"
        expect(member.member_id).not_to eq "ZZZZ9999"
      end
    end

    context "with invalid changes" do
      before { patch member_path(member), params: { member: { phone: "nope" } } }

      it "re-renders with errors and keeps the record unchanged" do
        expect(response).to have_http_status(:unprocessable_content)
        expect(member.reload.phone).to eq "512-555-0100"
      end
    end
  end
end
