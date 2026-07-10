module Ingest
  module Readers
    class Csv
      Result = Data.define(:errors, :headers, :rows)

      # Fatal, file-level problems only (not CSV / not UTF-8 / empty). Ragged rows are
      # per-row errors reported by the Validator with row numbers.
      # @param io [IO]
      # @return [Result] errors are fatal when present; otherwise headers + rows
      def self.read(io)
        raw = io.read.to_s
        return failure("File is empty.") if raw.empty?

        raw = raw.dup.force_encoding(Encoding::UTF_8)
        return failure("File is not valid UTF-8 text.") if invalid_utf8?(raw)

        headers, *rows = CSV.parse(raw.delete_prefix("﻿")) # strip BOM (Excel exports)
        return failure("File is empty.") if headers.nil?

        Result.new(errors: [], headers: headers.map { _1&.strip }, rows:)
      rescue CSV::MalformedCSVError => e
        failure("File is not valid CSV: #{e.message}")
      end

      def self.failure(message) = Result.new(errors: [message], headers: [], rows: [])

      # String has no #invalid_encoding? — name the negation once so guards read positively
      def self.invalid_utf8?(raw) = !raw.valid_encoding?
    end
  end
end
