class FlexibleDateType < ActiveModel::Type::Value
  FORMATS = ["%Y-%m-%d", "%m/%d/%Y"].freeze

  # @param value [Date, String, nil]
  # @return [Date, nil] nil when blank or unparseable
  def cast(value)
    return value if value.is_a?(Date)

    text = value.to_s.strip
    return nil if text.empty?

    # nil = unparseable; CastIntegrityValidator turns that into "is invalid", not "is required"
    FORMATS.lazy.filter_map { |format| parse(text, format) }.first
  end

  private

  # Date.strptime alone is too forgiving: it silently ignores trailing text and reads
  # "85" as year 85 AD. Demand full consumption and an unambiguous 4-digit year.
  def parse(text, format)
    parts = Date._strptime(text, format)
    return nil if parts.nil? || parts[:leftover].present? || parts.fetch(:year, 0) < 1000

    Date.new(parts[:year], parts[:mon], parts[:mday])
  rescue Date::Error
    nil
  end
end
