# Shared listing-page plumbing: allowlisted sort + shared search, with a filter
# hook. Subclasses supply SORTABLE, the DEFAULT_* constants, and #base_scope.
class ApplicationQuery
  def self.call(params)
    new(params).call
  end

  def initialize(params)
    @params = params
  end

  def call
    sort(filter(search(base_scope)))
  end

  private

  def base_scope
    raise NotImplementedError
  end

  def filter(scope)
    scope
  end

  def search(scope)
    scope.search(@params[:q])
  end

  def sort(scope)
    scope.order(column => direction)
  end

  def column
    self.class::SORTABLE.include?(@params[:sort]) ? @params[:sort] : self.class::DEFAULT_COLUMN
  end

  def direction
    %w[asc desc].include?(@params[:dir]) ? @params[:dir] : self.class::DEFAULT_DIRECTION
  end
end
