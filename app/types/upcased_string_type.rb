class UpcasedStringType < StrippedStringType
  # @return [String, nil] stripped and upcased; nil when blank
  def cast(value) = super&.upcase
end
