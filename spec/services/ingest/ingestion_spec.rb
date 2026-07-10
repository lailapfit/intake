require "rails_helper"

# Exercises ValidateFile + CommitUpload together — the two halves of one flow.
RSpec.describe "Ingestion" do
  subject(:upload) { validate_and_commit(csv, file_type: file_type) }

  let(:file_type) { "members" }

  def validate_and_commit(csv, file_type: "members")
    result = Ingest::ValidateFile.call(file_name: "test.csv", file_type: file_type,
                                       io: StringIO.new(csv))
    Ingest::CommitUpload.call(records: result.records, upload: result.upload) if result.upload.loadable?
    result.upload
  end

  describe "fatal errors" do
    context "with an empty file" do
      let(:csv) { "" }

      it "fails with a specific message" do
        expect(upload).to be_failed
        expect(upload.error_report["structural"]).to include("File is empty.")
      end
    end

    context "with a header-only file" do
      let(:csv) { CsvHelpers::MEMBER_HEADERS }

      it "fails with no-data-rows" do
        expect(upload.error_report["structural"]).to include("File contains no data rows.")
      end
    end

    context "with malformed CSV" do
      let(:csv) { %(#{CsvHelpers::MEMBER_HEADERS}\n"unclosed) }

      it "fails naming the parse problem" do
        expect(upload).to be_failed
        expect(upload.error_report["structural"].sole).to include("not valid CSV")
      end
    end

    context "with wrong headers" do
      let(:csv) { "Member ID,Wrong\nA1B2C3D4,x" }

      it "fails naming missing and unexpected headers, writing no member data" do
        expect(upload).to be_failed
        expect(upload.error_report["structural"])
          .to include(a_string_matching(/Missing header.*First Name/),
                      a_string_matching(/Unexpected header.*Wrong/))
        expect(Member.count).to eq 0
      end
    end
  end

  describe "row errors (all-or-nothing)" do
    context "with one bad row among good ones" do
      let(:csv) do
        members_csv(rows: [valid_member_row, valid_member_row(id: "B2C3D4E5", phone: "")])
      end

      it "persists the row-level log and blocks the load" do
        expect(upload).to be_validated
        expect(upload).not_to be_loadable
        expect(upload.valid_count).to eq 1
        error = upload.error_report["rows"].sole
        expect(error["messages"]).to include("Phone is required")
        expect(error["row"]).to eq 3
        expect(Member.count).to eq 0
      end
    end

    context "with a present but unparseable value" do
      let(:csv) { members_csv(rows: [valid_member_row(dob: "banana")]) }

      it "reports 'is invalid', not 'is required'" do
        expect(upload.error_report["rows"].sole["messages"].sole)
          .to match(/Date of Birth is invalid.*banana/)
      end
    end
  end

  describe "commit" do
    context "with a fully valid file" do
      let(:csv) { members_csv(rows: [valid_member_row]) }

      it "loads it and records counts" do
        expect(upload.reload).to be_loaded
        expect(upload.inserted_count).to eq 1
        expect(Member.sole).to have_attributes(first_name: "Jane", member_id: "A1B2C3D4", state: "TX")
      end
    end

    context "when a row matches an existing Member ID" do
      let!(:original) { validate_and_commit(members_csv(rows: [valid_member_row])) }

      let(:csv) { members_csv(rows: [valid_member_row(first: "Janet")]) }

      it "overwrites instead of duplicating" do
        expect(upload.reload.updated_count).to eq 1
        expect(Member.count).to eq 1
        expect(Member.sole.first_name).to eq "Janet"
      end
    end

    context "when a row matches an existing member by name/DOB/gender" do
      let!(:original) { validate_and_commit(members_csv(rows: [valid_member_row(id: "AAAA1111")])) }

      let(:csv) { members_csv(rows: [valid_member_row(id: "BBBB2222")]) }

      it "overwrites, adopting the new Member ID" do
        expect(upload.reload.updated_count).to eq 1
        expect(Member.count).to eq 1
        expect(Member.sole.member_id).to eq "BBBB2222"
      end
    end

    context "when an identity match rotates the member ID of a member with clinical data" do
      let!(:original) { validate_and_commit(members_csv(rows: [valid_member_row(id: "AAAA1111")])) }
      let!(:clinical) do
        validate_and_commit("Member ID,Diagnosis,Code,Active\nAAAA1111,Type 2 diabetes,E11.9,yes",
                            file_type: "conditions")
      end

      let(:csv) { members_csv(rows: [valid_member_row(id: "BBBB2222")]) }

      it "re-keys the clinical rows to the new ID and notes the rotation" do
        upload
        expect(Member.sole.conditions.sole.code).to eq "E11.9"
        expect(upload.reload.error_report["id_rotations"].sole)
          .to include("AAAA1111").and include("BBBB2222")
      end
    end

    context "when the two dedup keys match different members" do
      let!(:jane)  { validate_and_commit(members_csv(rows: [valid_member_row(id: "AAAA1111")])) }
      let!(:alice) { validate_and_commit(members_csv(rows: [valid_member_row(first: "Alice", id: "BBBB2222")])) }

      let(:csv) { members_csv(rows: [valid_member_row(id: "BBBB2222")]) }

      it "prefers the ID match and records a collision" do
        expect(upload.reload.error_report["collisions"].sole).to include("BBBB2222")
        expect(Member.find_by(member_id: "BBBB2222").first_name).to eq "Jane"
        expect(Member.find_by(member_id: "AAAA1111").first_name).to eq "Jane" # untouched
      end
    end

    context "when two existing members share the incoming row's identity" do
      # the factory's defaults match valid_member_row's identity (Jane Doe, 1980-01-02, F)
      let!(:older) { create(:member, member_id: "AAAA1111") }
      let!(:newer) { create(:member, member_id: "CCCC3333") }

      let(:csv) { members_csv(rows: [valid_member_row(id: "BBBB2222")]) }

      it "updates the most recently created twin and notes the ambiguity" do
        upload
        expect(newer.reload.member_id).to eq "BBBB2222"
        expect(older.reload.member_id).to eq "AAAA1111" # untouched
        expect(upload.reload.error_report["ambiguous_identities"].sole).to include("BBBB2222")
      end
    end

    context "when a later row matches an identity retired earlier in the same file" do
      let!(:original) { validate_and_commit(members_csv(rows: [valid_member_row(id: "AAAA1111")])) } # Jane Doe

      let(:csv) do
        members_csv(rows: [valid_member_row(first: "Janet", id: "AAAA1111"), # renames Jane → Janet
                           valid_member_row(id: "BBBB2222")])                # a NEW Jane Doe
      end

      it "inserts a new member instead of resurrecting the stale identity" do
        expect { upload }.to change(Member, :count).from(1).to(2)
        expect(Member.find_by(member_id: "AAAA1111").first_name).to eq "Janet"
        expect(Member.find_by(member_id: "BBBB2222").first_name).to eq "Jane"
      end
    end

    context "with intra-file duplicates" do
      let(:csv) { members_csv(rows: [valid_member_row, valid_member_row(first: "Janet")]) }

      it "collapses them, last row wins" do
        expect(upload.reload.inserted_count).to eq 1
        expect(upload.updated_count).to eq 1
        expect(Member.count).to eq 1
        expect(Member.sole.first_name).to eq "Janet"
      end
    end
  end

  describe "commit atomicity" do
    let(:csv) { members_csv(rows: [valid_member_row]) }

    it "rolls back the loaded rows when marking the upload loaded fails" do
      result = Ingest::ValidateFile.call(file_name: "test.csv", file_type: "members",
                                         io: StringIO.new(csv))
      allow(result.upload).to receive(:update!).and_raise(ActiveRecord::StatementInvalid, "boom")

      expect {
        begin
          Ingest::CommitUpload.call(records: result.records, upload: result.upload)
        rescue ActiveRecord::StatementInvalid
          nil
        end
      }.not_to change(Member, :count)
    end
  end

  describe "conditions" do
    subject(:upload) { validate_and_commit(csv, file_type: "conditions") }

    let(:base_csv) do
      "Member ID,Diagnosis,Code,Active\n" \
        "A1B2C3D4,Type 2 diabetes,E11.9,yes\n" \
        "ZZZZ9999,Hypertension,I10,"
    end
    let(:csv) { base_csv }

    it "upserts on (member_id, code), defaults blank Active to false, notes unknown IDs" do
      expect { upload }.to change(Condition, :count).to(2)
      expect(Condition.find_by(code: "E11.9").active).to be true
      expect(Condition.find_by(code: "I10").active).to be false
      expect(upload.reload.error_report["unknown_member_ids"]).to contain_exactly("A1B2C3D4", "ZZZZ9999")
    end

    context "when re-uploading the same natural keys" do
      let!(:original) { validate_and_commit(base_csv, file_type: "conditions") }

      let(:csv) { base_csv.sub(",yes", ",no") }

      it "overwrites instead of duplicating" do
        expect { upload }.not_to change(Condition, :count)
        expect(Condition.find_by(code: "E11.9").active).to be false
        expect(upload.reload.updated_count).to eq 2
      end

      it "preserves first-load provenance: created_at stays, updated_at moves" do
        first_loaded_at = Condition.find_by(code: "E11.9").created_at

        travel(3.days) { upload }

        expect(Condition.find_by(code: "E11.9").created_at).to eq first_loaded_at
        expect(Condition.find_by(code: "E11.9").updated_at).to be > first_loaded_at
      end
    end
  end
end
