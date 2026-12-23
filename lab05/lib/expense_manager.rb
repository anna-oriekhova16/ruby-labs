# frozen_string_literal: true

require_relative 'expense'

class ExpenseManager
  def initialize(storage)
    @storage = storage
    @expenses = @storage.load_expenses
  end

  def all
    @expenses.sort_by { |item| [item.date, item.id] }
  end

  def find_by_id(id)
    @expenses.find { |item| item.id == id }
  end

  def add(date:, amount_kopecks:, category:, description:)
    new_id = next_id
    expense = Expense.new(
      id: new_id,
      date: date,
      amount_kopecks: amount_kopecks,
      category: category,
      description: description
    )

    candidate = @expenses + [expense]
    persist(candidate)
    expense
  end

  def delete(id)
    target = find_by_id(id)
    return nil if target.nil?

    candidate = @expenses.reject { |item| item.id == id }
    persist(candidate)
    target
  end

  def filter(category: nil, from_date: nil, to_date: nil)
    parsed_from = from_date ? Expense.parse_date(from_date) : nil
    parsed_to = to_date ? Expense.parse_date(to_date) : nil

    if parsed_from && parsed_to && parsed_from > parsed_to
      raise ArgumentError, 'Початкова дата не може бути пізнішою за кінцеву.'
    end

    all.select do |item|
      category_ok = category.nil? || item.category == category
      from_ok = parsed_from.nil? || item.date >= parsed_from
      to_ok = parsed_to.nil? || item.date <= parsed_to
      category_ok && from_ok && to_ok
    end
  end

  def total_kopecks(items = @expenses)
    items.sum(&:amount_kopecks)
  end

  def totals_by_category
    Expense::CATEGORIES.each_with_object({}) do |cat, acc|
      acc[cat] = @expenses.select { |item| item.category == cat }.sum(&:amount_kopecks)
    end
  end

  def max_expenses
    return [] if @expenses.empty?

    max_amount = @expenses.map(&:amount_kopecks).max
    all.select { |item| item.amount_kopecks == max_amount }
  end

  def period_total_kopecks(from_date:, to_date:)
    total_kopecks(filter(from_date: from_date, to_date: to_date))
  end

  def import_from(import_path)
    records = @storage.load_for_import(import_path)
    current_id = next_id
    imported = records.each_with_index.map do |rec, idx|
      begin
        expense = Expense.new(
          id: current_id,
          date: rec[:date],
          amount_kopecks: rec[:amount_kopecks],
          category: rec[:category],
          description: rec[:description]
        )
        current_id += 1
        expense
      rescue ArgumentError => e
        raise ArgumentError, "Помилка валідації запису №#{idx + 1}: #{e.message}"
      end
    end

    persist(@expenses + imported)
    imported
  end

  private

  def next_id
    return 1 if @expenses.empty?

    @expenses.map(&:id).max + 1
  end

  def persist(updated_list)
    @storage.save_expenses(updated_list)
    @expenses = updated_list
  end
end
