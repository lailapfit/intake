module Ingest
  module Rows
    class ConditionRow < Base
      apply_schema FileSchema.for("conditions")
    end
  end
end
