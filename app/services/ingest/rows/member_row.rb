module Ingest
  module Rows
    class MemberRow < Base
      apply_schema FileSchema.for("members")
    end
  end
end
