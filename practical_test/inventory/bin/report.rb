# frozen_string_literal: true

require_relative '../lib/inventory'

default_path = File.expand_path('../data/products.json', __dir__)
target_path = ARGV[0] || default_path

begin
  items = Inventory.load(target_path)
  total_kopecks = Inventory.total(items)
  puts Inventory.format_uah(total_kopecks)
  exit 0
rescue Inventory::DataError => e
  warn "Помилка даних: #{e.message}"
  exit 2
rescue Inventory::ReadError => e
  warn "Помилка читання: #{e.message}"
  exit 3
end
