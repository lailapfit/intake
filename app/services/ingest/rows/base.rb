module Ingest
  module Rows
    class Base
      include ActiveModel::Model
      include ActiveModel::Attributes

      class << self
        attr_reader :schema

        # @param header_index [Hash{String => Integer}] header name → column position
        # @param raw [Array<String>] one CSV data line
        # @return [Rows::Base] a row instance with every cell assigned (and cast)
        def from_csv_row(header_index:, raw:)
          new(schema.to_h { |column| [column.attr, raw[header_index[column.header]]] })
        end

        private

        # Declarative, like `validates`/`has_many` themselves: a class method that walks
        # the schema at load time and declares attributes + validations.
        def apply_schema(schema)
          @schema = schema
          schema.each { |column| declare_column(column) }
        end

        def declare_column(column)
          declare_typed_attribute(column)
          declare_cast_integrity_check(column)
          declare_presence_check(column) if column.required
          declare_format_check(column) if column.format
        end

        # the setter now casts through the column's type, keeping the raw value alongside
        def declare_typed_attribute(column)
          attribute column.attr, column.type
        end

        # raw present but cast failed → "is invalid (expected …): got …"
        def declare_cast_integrity_check(column)
          validates column.attr, cast_integrity: { hint: column.hint }
        end

        # gate on the RAW value so "present but unparseable" reports "is invalid", not
        # "is required" — exactly one message fires per bad field. blank? (not
        # strip.empty?) so Unicode whitespace counts as blank, matching the string types.
        def declare_presence_check(column)
          validates column.attr,
                    if: -> { attribute_before_type_cast(column.attr).blank? },
                    presence: { message: "is required" }
        end

        def declare_format_check(column)
          validates column.attr, allow_blank: true,
                                 format: { message: format_message(column), with: column.format }
        end

        def format_message(column)
          "is invalid#{" (expected #{column.hint})" if column.hint}: got %{value}"
        end
      end

      # The *_before_type_cast suffix methods are ActiveRecord's BeforeTypeCast module and
      # are NOT included in plain ActiveModel::Attributes — but the AttributeSet still
      # stores the raw value, so expose it the same way ActiveRecord does.
      def attribute_before_type_cast(name) = @attributes[name.to_s].value_before_type_cast

      def to_record = attributes.symbolize_keys
    end
  end
end
