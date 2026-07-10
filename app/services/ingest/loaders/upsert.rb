module Ingest
  module Loaders
    # Conditions/Medications share one natural key — (member_id, code) — so a single
    # upsert_all against the unique index covers both. Rows referencing member IDs not
    # (yet) in Members load fine and are surfaced as a note (files arrive in any order).
    class Upsert
      # @param model [Class] Condition or Medication
      # @param records [Array<Hash>] cast rows from Validator#call
      # @param upload [Upload] stamped onto every written row
      # @return [Stats] counts plus an unknown-member-IDs note
      def self.call(model:, records:, upload:)
        new(model:, records:, upload:).call
      end

      def initialize(model:, records:, upload:)
        @model = model
        @records = dedupe(records)
        @upload = upload
      end

      def call
        return Stats.new(inserted: 0, notes: {}, updated: 0) if @records.empty?

        updated = @records.count { |record| existing_keys.include?([record[:member_id], record[:code]]) }
        upsert_rows
        Stats.new(inserted: @records.size - updated, notes: notes, updated: updated)
      end

      private

      # intra-file duplicates on the natural key: last row wins
      def dedupe(records)
        records.reverse.uniq { |record| [record[:code], record[:member_id]] }.reverse
      end

      def existing_keys
        @existing_keys ||= @model.where(member_id: member_ids).pluck(:member_id, :code).to_set
      end

      def known_member_ids
        @known_member_ids ||= Member.where(member_id: member_ids).pluck(:member_id).to_set
      end

      def member_ids
        @member_ids ||= @records.map { _1[:member_id] }.uniq
      end

      def unknown_member_ids
        member_ids.reject { known_member_ids.include?(_1) }
      end

      def notes
        { unknown_member_ids: unknown_member_ids }.compact_blank
      end

      # timestamps come from record_timestamps, NOT the rows: an explicit created_at
      # would land in the ON CONFLICT UPDATE SET and erase first-load provenance
      def upsert_rows
        rows = @records.map { _1.merge(upload_id: @upload.id) }
        @model.upsert_all(rows, record_timestamps: true, unique_by: [:member_id, :code])
      end
    end
  end
end
