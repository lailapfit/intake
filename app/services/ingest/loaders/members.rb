module Ingest
  module Loaders
    # Dual-key dedup: match by Member ID first, then by (first name, last name, DOB,
    # gender); overwrite on match, insert otherwise. Preloads only candidate members —
    # rows matching an incoming ID or DOB — so memory tracks file size, not table size.
    class Members
      # @param records [Array<Hash>] cast rows from Validator#call
      # @param upload [Upload] stamped onto every written row
      # @return [Stats] insert/update counts plus collision/ID-rotation notes
      def self.call(records:, upload:)
        new(records:, upload:).call
      end

      def initialize(records:, upload:)
        @ambiguities = []
        @collisions = []
        @id_rotations = []
        @inserted = 0
        @records = records
        @updated = 0
        @upload = upload
      end

      def call
        @records.each { |attrs| upsert(attrs) }
        Stats.new(inserted: @inserted, notes: notes, updated: @updated)
      end

      private

      def by_id
        @by_id ||= candidates.index_by(&:member_id)
      end

      def by_identity
        @by_identity ||= candidates.index_by { |member| identity(member) }
      end

      # one query for every member this file could touch; anything else is unreachable.
      # Ordered so identity twins resolve deterministically: index_by keeps the last
      # (= most recently created) member per tuple.
      def candidates
        @candidates ||= Member.dedup_candidates(dobs: @records.map { _1[:dob] },
                                                member_ids: @records.map { _1[:member_id] })
                              .order(:id).to_a
      end

      # identity tuples that point at MORE than one existing member — matches against
      # these are guesses (newest wins) and get surfaced as a note
      def ambiguous_identities
        @ambiguous_identities ||= candidates.map { identity(_1) }.tally
                                            .filter_map { |tuple, count| tuple if count > 1 }.to_set
      end

      def upsert(attrs)
        existing_member = match_for(attrs)

        if existing_member
          overwrite(attrs: attrs, member: existing_member)
        else
          insert(attrs)
        end
      end

      def match_for(attrs)
        id_match = by_id[attrs[:member_id]]
        identity_match = by_identity[identity_for(attrs)]
        record_collision(attrs) if collision?(id_match:, identity_match:)
        record_ambiguity(attrs) if ambiguous_match?(attrs: attrs, id_match:, identity_match:)

        id_match || identity_match # ID wins — see README
      end

      # the two dedup keys point at two *different* existing members
      def collision?(id_match:, identity_match:)
        id_match && identity_match && id_match != identity_match
      end

      # an identity-only match against a tuple several existing members share — the
      # pick (newest twin) is a guess, so it gets surfaced as a note
      def ambiguous_match?(attrs:, id_match:, identity_match:)
        id_match.nil? && identity_match && ambiguous_identities.include?(identity_for(attrs))
      end

      def overwrite(attrs:, member:)
        untrack(member) # the overwrite may change either key; drop the stale ones first
        previous_id = member.member_id

        member.update!(attrs.merge(upload: @upload)) # includes member_id on identity match
        rekey_children(from: previous_id, to: member.member_id) if member.member_id != previous_id
        @updated += 1

        track(member)
      end

      # conditions/medications follow the business key — an ID rotation would strand
      # them under the retired ID. Rows whose (member_id, code) already exists under
      # the new ID stay put rather than violating the unique index.
      def rekey_children(from:, to:)
        moved = [Condition, Medication].sum do |model|
          model.where(member_id: from)
               .where.not(code: model.where(member_id: to).select(:code))
               .update_all(member_id: to)
        end
        @id_rotations << "#{from} rotated to #{to} (matched by name/DOB/gender); " \
                         "#{moved} linked #{'row'.pluralize(moved)} re-keyed."
      end

      def insert(attrs)
        track(Member.create!(attrs.merge(upload: @upload)))
        @inserted += 1
      end

      # keep maps mirroring the table as rows land → intra-file duplicates collapse
      # (last row wins) and retired IDs/identities stop matching
      def track(member)
        by_id[member.member_id] = member
        by_identity[identity(member)] = member
      end

      def untrack(member)
        by_id.delete(member.member_id)
        by_identity.delete(identity(member))
      end

      def record_collision(attrs)
        @collisions << "#{attrs[:member_id]} also matched a different member by name/DOB/gender; ID match won."
      end

      def record_ambiguity(attrs)
        @ambiguities << "#{attrs[:member_id]}: several existing members share this name/DOB/gender; " \
                        "the most recently created one was updated."
      end

      def notes
        { ambiguous_identities: @ambiguities, collisions: @collisions,
          id_rotations: @id_rotations }.compact_blank
      end

      def identity(member)
        Member.identity_key(dob: member.dob, first_name: member.first_name, gender: member.gender,
                            last_name: member.last_name)
      end

      def identity_for(attrs)
        Member.identity_key(dob: attrs[:dob], first_name: attrs[:first_name], gender: attrs[:gender],
                            last_name: attrs[:last_name])
      end
    end
  end
end
