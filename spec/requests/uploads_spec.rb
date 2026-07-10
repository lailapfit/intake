require "rails_helper"

RSpec.describe "Uploads", type: :request do
  describe "GET /" do
    let!(:upload) { create(:upload, file_name: "roster.csv") }

    context "when the search param is not a string" do
      before { get root_path(q: ["roster"]) }

      it "applies no filter instead of crashing" do
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("roster.csv")
      end
    end
  end

  describe "POST /uploads" do
    context "without a file" do
      before { post uploads_path, params: { file_type: "members" } }

      it "redirects back with guidance" do
        expect(response).to redirect_to(root_path)
        follow_redirect!
        expect(response.body).to include("Choose a file type and a CSV file.")
      end
    end

    context "when the file param is not an uploaded file" do
      before { post uploads_path, params: { file: "hello", file_type: "members" } }

      it "redirects back with guidance instead of crashing" do
        expect(response).to redirect_to(root_path)
        follow_redirect!
        expect(response.body).to include("Choose a file type and a CSV file.")
      end
    end

    context "with an unknown file type" do
      before { post uploads_path, params: { file: csv_upload("x"), file_type: "hackers" } }

      it "redirects back" do
        expect(response).to redirect_to(root_path)
      end
    end

    context "with a fully valid file" do
      before do
        post uploads_path, params: { file: csv_upload(members_csv(rows: [valid_member_row])),
                                     file_type: "members" }
        follow_redirect!
      end

      it "loads immediately — no confirm step — and reports counts" do
        expect(response.body).to include("test.csv loaded — 1 inserted, 0 updated.")
        expect(Member.count).to eq 1
        expect(Upload.sole).to be_loaded
      end
    end

    context "with a bad row" do
      before do
        csv = members_csv(rows: [valid_member_row, valid_member_row(id: "B2C3D4E5", phone: "")])
        post uploads_path, params: { file: csv_upload(csv), file_type: "members" }
        follow_redirect!
      end

      it "shows distinct row errors, blocks the load, writes nothing" do
        expect(response.body).to include("Phone is required").and include("Upload blocked")
        expect(Member.count).to eq 0
      end
    end
  end
end
