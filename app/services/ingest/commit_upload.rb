module Ingest
  # Step 2 of 2: guarded by Upload#loadable? at the controller, so it only ever runs
  # against a fully valid file — all-or-nothing. Sole writer of member data.
  # @see ValidateFile
  class CommitUpload
    LOADERS = {
      "conditions" => ->(records:, upload:) { Loaders::Upsert.call(model: Condition, records:, upload:) },
      "medications" => ->(records:, upload:) { Loaders::Upsert.call(model: Medication, records:, upload:) },
      "members" => ->(records:, upload:) { Loaders::Members.call(records:, upload:) }
    }.freeze

    # @param records [Array<Hash>] cast rows from the ValidateFile step
    # @param upload [Upload] must be loadable? — fully valid, not yet loaded
    # @return [Loaders::Stats]
    def self.call(records:, upload:)
      new(records:, upload:).call
    end

    def initialize(records:, upload:)
      @records = records
      @upload = upload
    end

    # one transaction: the rows and the upload's "loaded" status land (or roll back) together
    def call
      ActiveRecord::Base.transaction do
        stats = loader.call(records: @records, upload: @upload)
        @upload.update!(error_report: report_with_notes(stats), inserted_count: stats.inserted,
                        status: :loaded, updated_count: stats.updated)
        stats
      end
    end

    private

    def loader
      LOADERS.fetch(@upload.file_type)
    end

    def report_with_notes(stats)
      (@upload.error_report || {}).merge(stats.notes).presence
    end
  end
end
