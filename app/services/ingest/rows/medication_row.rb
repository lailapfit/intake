module Ingest
  module Rows
    class MedicationRow < Base
      apply_schema FileSchema.for("medications")
    end
  end
end
