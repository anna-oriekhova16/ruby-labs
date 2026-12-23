# frozen_string_literal: true

require_relative '../lib/discount_rules'
require_relative '../lib/order_processor'
require_relative '../lib/order_statistics'

def print_section(title, lines)
  puts "\n=== #{title} ==="
  if lines.empty?
    puts '(немає записів)'
  else
    lines.each { |line| puts line }
  end
end

orders = [
  { id: 101, customer: 'Viktor', amount: 145_000, status: :paid, category: :electronics },
  { id: 102, customer: 'Olena', amount: 75_000, status: :paid, category: :books },
  { id: 103, customer: 'Bohdan', amount: 110_000, status: :paid, category: :books },
  { id: 104, customer: 'Natalia', amount: 52_000, status: :pending, category: :clothing },
  { id: 105, customer: 'Stepan', amount: 89_000, status: :cancelled, category: :electronics },
  { id: 106, customer: 'Yulia', amount: 130_000, status: :pending, category: :clothing }
].freeze

describe_order = proc do |order|
  format(
    '#%d | %-8s | %-11s | %-9s | %s',
    order[:id],
    order[:customer],
    order[:category],
    order[:status],
    OrderProcessor.format_uah(order[:amount])
  )
end

print_section('ПОЧАТКОВІ ЗАМОВЛЕННЯ', OrderProcessor.process_orders(orders, describe_order))

paid_only = OrderProcessor.filter_orders(orders) { |o| o[:status] == :paid }
print_section('ОПЛАЧЕНІ ЗАМОВЛЕННЯ', OrderProcessor.process_orders(paid_only, describe_order))

books_only = OrderProcessor.filter_orders(orders) { |o| o[:category] == :books }
print_section('КАТЕГОРІЯ BOOKS', OrderProcessor.process_orders(books_only, describe_order))

expensive_only = OrderProcessor.filter_orders(orders) { |o| o[:amount] > 100_000 }
print_section('ПОНАД 1000.00 UAH', OrderProcessor.process_orders(expensive_only, describe_order))

[
  ['ЗНИЖКА 10% (ПОНАД 1000 UAH)', DiscountRules::HIGH_VALUE_DISCOUNT],
  ['ЗНИЖКА 5% (BOOKS)', DiscountRules::BOOKS_DISCOUNT],
  ['ЗНИЖКА 15% (ELECTRONICS)', DiscountRules::ELECTRONICS_DISCOUNT]
].each do |label, rule|
  discounted = orders.map { |order| OrderProcessor.apply_discount(order, rule) }
  print_section(label, OrderProcessor.process_orders(discounted, describe_order))
end

stats = OrderStatistics.calculate(orders)
puts "\n=== СТАТИСТИКА ==="
puts "Total orders: #{stats[:total_orders]}"
puts "Paid orders: #{stats[:paid_orders]}"
puts "Total paid amount: #{OrderProcessor.format_uah(stats[:total_paid_amount])}"
puts "Average paid amount: #{OrderProcessor.format_uah(stats[:average_paid_amount])}"

print_section('ПЕРЕВІРКА НЕЗМІННОСТІ ПОЧАТКОВИХ ДАНИХ', OrderProcessor.process_orders(orders, describe_order))
