# frozen_string_literal: true

module OrderStatistics
  module_function

  def calculate(orders)
    paid_orders = orders.select { |order| order[:status] == :paid }
    paid_count = paid_orders.length
    total_paid = paid_orders.reduce(0) { |acc, order| acc + order[:amount] }
    average_paid = paid_count.zero? ? 0 : (Rational(total_paid, paid_count)).round

    {
      total_orders: orders.length,
      paid_orders: paid_count,
      total_paid_amount: total_paid,
      average_paid_amount: average_paid
    }
  end
end
