module ApplicationHelper
  # @param label [String] tab text
  # @param path [String] tab destination; also decides which tab reads as active
  # @return [ActiveSupport::SafeBuffer]
  def nav_tab(label:, path:)
    active = (path == members_path) == (controller_name == "members")
    classes = active ? "border-blue-700 font-semibold text-slate-900"
                     : "border-transparent text-slate-500 hover:text-slate-900"
    link_to label, path, class: "border-b-2 py-4 #{classes}"
  end

  # @param time [Time, ActiveSupport::TimeWithZone]
  # @return [String] e.g. "Jul 9, 2026 · 9:15 PM"
  def short_timestamp(time)
    time.strftime("%b %-d, %Y · %-l:%M %p")
  end
end
