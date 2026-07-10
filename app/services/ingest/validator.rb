module Ingest
  # Thin orchestration: header check (schema-driven, fatal), then per-row checks —
  # column count, instantiate + valid? — translating ActiveModel errors back into
  # CSV vocabulary (header names, 1-based file line numbers).
  class Validator
    Result = Data.define(:records, :row_errors, :structural_errors) do
      def valid? = row_errors.empty? && structural_errors.empty?
    end

    # @param file_type [String] one of Upload::FILE_TYPES
    # @param headers [Array<String>] first CSV line, already stripped
    # @param rows [Array<Array<String>>] data lines
    # @return [Result] structural errors, per-row errors, and cast records
    def self.call(...)
      new(...).call
    end

    def initialize(file_type:, headers:, rows:)
      @headers = headers
      @row_class = Rows.for(file_type)
      @rows = rows
      @schema = FileSchema.for(file_type)
    end

    def call
      return Result.new(records: [], row_errors: [], structural_errors: header_errors) if header_errors.any?

      records, row_errors = partition_rows
      Result.new(records: records, row_errors: row_errors, structural_errors: [])
    end

    private

    # every row lands in exactly one bucket: a loadable record or a row error
    def partition_rows
      records = []
      row_errors = []

      @rows.each_with_index do |raw, index|
        error, record = check_row(line: index + 2, raw:) # +2: 1-based + header row

        if error
          row_errors << error
        else
          records << record
        end
      end

      [records, row_errors]
    end

    def check_row(line:, raw:)
      return [column_count_error(line:, size: raw.size), nil] if raw.size != @headers.size

      row = @row_class.from_csv_row(header_index:, raw:)
      return [nil, row.to_record] if row.valid?

      [{ messages: row.errors.map { "#{header_for[_1.attribute]} #{_1.message}" }, row: line }, nil]
    end

    def column_count_error(line:, size:)
      { messages: ["Wrong column count — expected #{@headers.size}, found #{size}"], row: line }
    end

    def header_errors
      @header_errors ||= [
        ("Duplicate header(s): #{duplicate_headers.join(', ')}" if duplicate_headers.any?),
        ("Missing header(s): #{missing_headers.join(', ')}" if missing_headers.any?),
        ("Unexpected header(s): #{unexpected_headers.join(', ')}" if unexpected_headers.any?)
      ].compact
    end

    # fatal: header_index resolves by first occurrence, so a duplicate column's
    # data would be silently dropped
    def duplicate_headers
      @duplicate_headers ||= @headers.tally.filter_map { |header, count| header if count > 1 }
    end

    def expected_headers
      @schema.map(&:header)
    end

    def missing_headers
      @missing_headers ||= expected_headers - @headers
    end

    def unexpected_headers
      @unexpected_headers ||= @headers - expected_headers
    end

    def header_for
      @header_for ||= @schema.to_h { [_1.attr, _1.header] } # attr → CSV header
    end

    def header_index
      @header_index ||= @schema.to_h { [_1.header, @headers.index(_1.header)] } # by name, not position
    end
  end
end
