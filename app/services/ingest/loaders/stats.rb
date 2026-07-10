module Ingest
  module Loaders
    # Uniform result contract for every loader: write counts plus a notes hash
    # (note name → list of messages/IDs) that the commit step merges into the
    # upload's report without knowing any loader-specific keys.
    Stats = Data.define(:inserted, :notes, :updated)
  end
end
