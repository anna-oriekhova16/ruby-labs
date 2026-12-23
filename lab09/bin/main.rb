# frozen_string_literal: true

require_relative '../lib/event_bus'
require_relative '../lib/rate_limiter'

bus = EventBus.new
limiter = RateLimiter.create_rate_limiter(2)

bus.on_error do |event, error, subscriber_id|
  puts "[ПОМИЛКА] Подія=#{event}, підписник=##{subscriber_id}: #{error.message}"
end

# Фільтр: пропускаємо лише замовлення з додатною сумою
bus.add_filter(:order_created, ->(payload) { payload[:total].is_a?(Numeric) && payload[:total].positive? })

# Middleware 1: нормалізація та логування
bus.use(lambda do |payload, next_handler|
  enriched = payload.merge(currency: 'UAH')
  puts "[MW:log] Обробка замовлення ##{enriched[:id]} (#{enriched[:customer]})"
  next_handler.call(enriched)
end)

# Middleware 2: блокування замовлень із позначкою blocked
bus.use(lambda do |payload, next_handler|
  if payload[:blocked]
    puts "[MW:block] Замовлення ##{payload[:id]} заблоковано."
    next
  end
  next_handler.call(payload)
end)

# Middleware 3: ліміт публікацій через замикання
bus.use(lambda do |payload, next_handler|
  unless limiter.call(payload)
    puts "[MW:limit] Перевищено ліміт публікацій для замовлення ##{payload[:id]}."
    next
  end
  next_handler.call(payload)
end)

first_sub = bus.subscribe(:order_created) do |payload|
  puts "[Підписник #1] Підтвердження надіслано клієнту #{payload[:customer]} (#{payload[:total]} #{payload[:currency]})"
end

bus.subscribe(:order_created) do |_payload|
  raise 'Зовнішній сервіс сповіщень тимчасово недоступний'
end

events = [
  { id: 1, customer: 'Kateryna', total: 650 },
  { id: 2, customer: 'Taras', total: 0 },
  { id: 3, customer: 'Andrii', total: 320, blocked: true },
  { id: 4, customer: 'Oksana', total: 480 },
  { id: 5, customer: 'Bohdan', total: 710 }
]

puts '=== ДЕМОНСТРАЦІЯ EVENT BUS ==='
events.each do |order|
  bus.unsubscribe(:order_created, first_sub) if order[:id] == 4
  puts "\n--- Публікація замовлення ##{order[:id]} ---"
  bus.publish(:order_created, order)
end

summary = bus.stats
puts "\n=== СТАТИСТИКА ==="
puts "Опубліковано подій: #{summary[:published]}"
puts "Успішних викликів обробників: #{summary[:succeeded]}"
puts "Помилок: #{summary[:errors]}"
puts "Відхилено подій: #{summary[:rejected]}"
