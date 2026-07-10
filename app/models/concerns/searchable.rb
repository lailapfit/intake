module Searchable
  extend ActiveSupport::Concern

  class_methods do
    # Declares a `search` scope: escaped substring match over the given columns.
    # Blank or non-string input (e.g. a crafted ?q[]= param) applies no filter.
    def searches_by(*columns)
      scope :search, ->(query) {
        next all unless query.is_a?(String) && query.present?

        term = "%#{sanitize_sql_like(query.strip)}%"
        where(columns.map { "#{_1} LIKE :term" }.join(" OR "), term: term)
      }
    end
  end
end
