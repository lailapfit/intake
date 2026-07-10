module Ingest
  # Row classes are the schema compiled into ActiveModel.
  # @see Rows::Base.apply_schema
  module Rows
    # @param file_type [String] one of Upload::FILE_TYPES ("members" → Rows::MemberRow)
    # @return [Class<Rows::Base>]
    def self.for(file_type) = const_get(:"#{file_type.singularize.camelize}Row")
  end
end
