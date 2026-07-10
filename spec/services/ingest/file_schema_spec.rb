require "rails_helper"

# The registry IS the extension point ("new file type = schema entry + row class +
# loader line") — these specs fail loudly when a new type lands in one table but
# not the others.
RSpec.describe Ingest::FileSchema do
  describe "registry consistency" do
    it "has a schema for every uploadable file type" do
      expect(described_class::SCHEMAS.keys).to match_array(Upload::FILE_TYPES)
    end

    it "has a loader for every uploadable file type" do
      expect(Ingest::CommitUpload::LOADERS.keys).to match_array(Upload::FILE_TYPES)
    end

    Upload::FILE_TYPES.each do |file_type|
      context "for #{file_type}" do
        subject(:schema) { described_class.for(file_type) }

        it "compiles into the row class" do
          expect(Ingest::Rows.for(file_type).schema).to eq schema
        end

        it "declares unique headers" do
          headers = schema.map(&:header)
          expect(headers).to eq headers.uniq
        end
      end
    end

    context "with an unknown file type" do
      subject(:lookup) { described_class.for("claims") }

      it "raises instead of guessing" do
        expect { lookup }.to raise_error(KeyError)
      end
    end
  end
end
