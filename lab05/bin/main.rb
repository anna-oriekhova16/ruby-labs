# frozen_string_literal: true

require_relative '../lib/expense_tracker'

data_path = File.expand_path('../data/expenses.json', __dir__)

begin
  ExpenseTracker.new(data_path: data_path).run
rescue ExpenseStorage::StorageError => e
  warn "Критична помилка сховища: #{e.message}"
  exit 1
end
