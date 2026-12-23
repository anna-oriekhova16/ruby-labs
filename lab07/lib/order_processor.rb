# frozen_string_literal: true

module OrderProcessor
  module_function

  def filter_orders(orders)
    return [] if orders.empty?
    raise ArgumentError, 'Необхідно передати блок умови фільтрації.' unless block_given?

    orders.select { |order| yield(order) }
  end

  def apply_discount(order, rule)
    new_amount = rule.call(order)
    order.merge(amount: new_amount)
  end

  def process_orders(orders, operation)
    orders.map { |order| operation.call(order) }
  end

  def format_uah(kopecks)
    whole, cents = kopecks.divmod(100)
    format('%d.%02d UAH', whole, cents)
  end
end
