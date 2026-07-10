class StrictBoolType < ActiveModel::Type::Value
  FALSEY = %w[0 false n no].freeze
  TRUTHY = %w[1 true y yes].freeze

  # @param value [Boolean, String, nil]
  # @return [Boolean, nil] blank → false (assignment rule); nil when unrecognized
  def cast(value)
    return value if value == true || value == false

    text = value.to_s.strip.downcase
    return false if text.empty?         # assignment: blank Active = false
    return false if FALSEY.include?(text)
    return true if TRUTHY.include?(text)

    nil                                 # unparseable — CastIntegrityValidator reports it
  end
end
