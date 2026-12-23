# frozen_string_literal: true

module RateLimiter
  module_function

  def create_rate_limiter(limit)
    unless limit.is_a?(Integer) && limit >= 0
      raise ArgumentError, "Ліміт має бути невід'ємним цілим числом."
    end

    counter = 0
    lambda do |_payload = nil|
      return false if counter >= limit

      counter += 1
      true
    end
  end
end
