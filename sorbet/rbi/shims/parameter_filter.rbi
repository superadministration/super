# typed: true

class ActionDispatch::Http::ParameterFilter
  def initialize(filters = []); end
  def filter(params); end
end

class ActiveSupport::ParameterFilter
  def initialize(filters = [], mask: "[FILTERED]"); end
  def filter(params); end
end
