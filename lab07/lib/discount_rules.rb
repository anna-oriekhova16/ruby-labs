# frozen_string_literal: true

module DiscountRules
  THRESHOLD_KOPECKS = 100_000 # 1000.00 грн

  HIGH_VALUE_DISCOUNT = lambda do |order|
    if order[:amount] > THRESHOLD_KOPECKS
      (Rational(order[:amount]) * Rational(90, 100)).round
    else
      order[:amount]
    end
  end

  BOOKS_DISCOUNT = lambda do |order|
    if order[:category] == :books
      (Rational(order[:amount]) * Rational(95, 100)).round
    else
      order[:amount]
    end
  end

  ELECTRONICS_DISCOUNT = lambda do |order|
    if order[:category] == :electronics
      (Rational(order[:amount]) * Rational(85, 100)).round
    else
      order[:amount]
    end
  end
end
