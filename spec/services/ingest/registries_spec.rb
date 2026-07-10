require "rails_helper"

# A new file type must land in the schema, a row class, and a loader entry. This pins
# the registries together so a partial addition fails here instead of at runtime.
RSpec.describe "Ingest file-type registries" do
  it "agree on the supported file types" do
    expect(Upload::FILE_TYPES).to match_array(Ingest::FileSchema::SCHEMAS.keys)
    expect(Ingest::CommitUpload::LOADERS.keys).to match_array(Upload::FILE_TYPES)
  end

  it "resolve a schema-backed row class for every file type" do
    Upload::FILE_TYPES.each do |file_type|
      row_class = Ingest::Rows.for(file_type)
      expect(row_class.ancestors).to include(Ingest::Rows::Base)
      expect(row_class.schema).to eq(Ingest::FileSchema.for(file_type))
    end
  end
end
