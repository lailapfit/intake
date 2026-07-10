# Cast produced nil but the user supplied something → the input was INVALID, not missing.
# Safe on every column: the string types only cast to nil when the raw value was blank
# anyway, which the early return covers. (Signature is fixed by ActiveModel::EachValidator.)
# @see Ingest::Rows::Base its production hosts, which expose #attribute_before_type_cast
class CastIntegrityValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    raw = record.attribute_before_type_cast(attribute)
    return if raw.blank? || !value.nil? # blank? = the same rule the presence gate uses

    hint = options[:hint] && " (expected #{options[:hint]})"
    record.errors.add(attribute, "is invalid#{hint}: got #{raw.to_s.truncate(30).inspect}")
  end
end
