module UploadsHelper
  STATUS_BADGE_STYLES = {
    "failed" => "bg-red-100 text-red-700",
    "loaded" => "bg-green-100 text-green-700",
    "validated" => "bg-amber-100 text-amber-700"
  }.freeze

  # Just the mapping — markup stays in the view.
  # @param status [String] Upload#status
  # @return [String] Tailwind classes for the status badge
  def upload_status_classes(status)
    STATUS_BADGE_STYLES.fetch(status)
  end
end
