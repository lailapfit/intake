# CSV cells arrive as strings; these types coerce leniently without losing information.
# A failed cast yields nil for the cast value while ActiveModel keeps the raw input
# reachable via <attr>_before_type_cast (the same mechanism NumericalityValidator uses).
# @see CastIntegrityValidator
class StrippedStringType < ActiveModel::Type::Value
  # @return [String, nil] stripped; nil when blank
  def cast(value) = value.to_s.strip.presence
end
