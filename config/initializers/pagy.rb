require "pagy/extras/overflow"

Pagy::DEFAULT[:limit] = 25
Pagy::DEFAULT[:overflow] = :last_page # graceful when a filter shrinks the result set
Pagy::DEFAULT.freeze
