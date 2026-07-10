module Ingest
  # Step 1 of 2: parse + validate, persist the report on an Upload with the raw CSV
  # attached. Touches only the uploads table — "validate before writing anything."
  # The cast records ride along so a loadable file commits without a second parse.
  # @see CommitUpload
  class ValidateFile
    Result = Data.define(:records, :upload)

    # @param file_name [String] original client file name
    # @param file_type [String] one of Upload::FILE_TYPES
    # @param io [IO] the uploaded CSV
    # @return [Result] the persisted Upload ("validated" or "failed") plus cast records
    def self.call(...)
      new(...).call
    end

    def initialize(file_name:, file_type:, io:)
      @file_name = file_name
      @file_type = file_type
      @io = io
    end

    def call
      # read once; attach and parse each get their own IO (ActiveStorage checksums at
      # attach but uploads at save — sharing a stream with the parser corrupts both)
      content = @io.read

      upload = Upload.new(file_name: @file_name, file_type: @file_type)
      upload.file.attach(content_type: "text/csv", filename: @file_name, io: StringIO.new(content))

      records = apply(read: Readers::Csv.read(StringIO.new(content)), upload:)
      upload.save!
      Result.new(records: records, upload: upload)
    end

    private

    # @return [Array<Hash>] cast records — empty whenever the file isn't fully parseable
    def apply(read:, upload:)
      return fatal(errors: read.errors, upload:) if read.errors.any?
      return fatal(errors: ["File contains no data rows."], upload:) if read.rows.empty?

      result = Validator.call(file_type: @file_type, headers: read.headers, rows: read.rows)
      if result.structural_errors.any?
        return fatal(errors: result.structural_errors, total: read.rows.size, upload:)
      end

      upload.assign_attributes(
        error_report: ({ rows: result.row_errors } if result.row_errors.any?),
        status: :validated,
        total_rows: read.rows.size,
        valid_count: result.records.size
      )
      result.records
    end

    def fatal(errors:, upload:, total: 0)
      upload.assign_attributes(error_report: { structural: errors }, status: :failed, total_rows: total)
      []
    end
  end
end
