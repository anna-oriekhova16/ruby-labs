# frozen_string_literal: true

require_relative 'expense'
require_relative 'expense_manager'
require_relative 'expense_storage'

class ExpenseTracker
  def initialize(data_path:, input: $stdin, output: $stdout)
    @input = input
    @output = output
    @storage = ExpenseStorage.new(data_path)
    @manager = ExpenseManager.new(@storage)
  end

  def run
    loop do
      print_menu
      choice = read_line
      break if choice.nil? || choice == '0'

      handle_choice(choice)
    rescue StandardError => e
      @output.puts "Помилка: #{e.message}"
    end

    @output.puts 'Роботу завершено.'
  end

  private

  def handle_choice(choice)
    case choice
    when '1' then add_expense_flow
    when '2' then print_table(@manager.all, 'УСІ ВИТРАТИ')
    when '3' then filter_flow
    when '4' then delete_flow
    when '5' then statistics_flow
    when '6' then import_flow
    else @output.puts 'Невідомий пункт меню. Оберіть число від 0 до 6.'
    end
  end

  def print_menu
    @output.puts "\n=== EXPENSE TRACKER ==="
    @output.puts '1 - Додати витрату'
    @output.puts '2 - Показати всі витрати'
    @output.puts '3 - Фільтрувати витрати'
    @output.puts '4 - Видалити витрату за ID'
    @output.puts '5 - Статистика'
    @output.puts '6 - Імпортувати з JSON'
    @output.puts '0 - Вихід'
    @output.print 'Ваш вибір: '
  end

  def add_expense_flow
    @output.print 'Дата (YYYY-MM-DD): '
    date = read_line
    return if date.nil?

    @output.print 'Сума (у грн, наприклад 145.50): '
    raw_amount = read_line
    return if raw_amount.nil?

    amount_kopecks = Expense.parse_amount_to_kopecks(raw_amount)

    category = choose_category(allow_skip: false)
    return if category.nil?

    @output.print 'Опис: '
    description = read_line
    return if description.nil?

    expense = @manager.add(
      date: date,
      amount_kopecks: amount_kopecks,
      category: category,
      description: description
    )
    @output.puts "Додано витрату ##{expense.id} (#{expense.formatted_amount})."
  end

  def filter_flow
    category = choose_category(allow_skip: true)

    @output.print 'Дата від (YYYY-MM-DD, Enter - пропустити): '
    from_raw = read_line
    from_date = from_raw.nil? || from_raw.empty? ? nil : from_raw

    @output.print 'Дата до (YYYY-MM-DD, Enter - пропустити): '
    to_raw = read_line
    to_date = to_raw.nil? || to_raw.empty? ? nil : to_raw

    results = @manager.filter(category: category, from_date: from_date, to_date: to_date)
    print_table(results, 'РЕЗУЛЬТАТ ФІЛЬТРАЦІЇ')
  end

  def delete_flow
    @output.print 'Введіть ID витрати для видалення: '
    raw = read_line
    return if raw.nil?
    raise ArgumentError, 'ID має бути додатним цілим числом.' unless raw.match?(/\A\d+\z/)

    id = raw.to_i
    target = @manager.find_by_id(id)
    if target.nil?
      @output.puts "Витрату з ID #{id} не знайдено."
      return
    end

    @output.print "Видалити ##{target.id} (#{target.date}, #{target.formatted_amount}, #{target.description})? (y/n): "
    answer = read_line&.downcase
    if %w[y yes т так].include?(answer)
      @manager.delete(id)
      @output.puts "Витрату ##{id} видалено."
    else
      @output.puts 'Видалення скасовано.'
    end
  end

  def statistics_flow
    items = @manager.all
    if items.empty?
      @output.puts 'Список витрат порожній - статистика недоступна.'
      return
    end

    @output.puts "\n=== СТАТИСТИКА ==="
    @output.puts "Загальна кількість записів: #{items.length}"
    @output.puts "Загальна сума: #{Expense.format_money(@manager.total_kopecks)}"
    @output.puts "\nСуми за категоріями:"
    @manager.totals_by_category.each do |cat, sum|
      @output.puts format('  %-15s %s', cat, Expense.format_money(sum))
    end

    @output.puts "\nНайбільші витрати:"
    @manager.max_expenses.each do |item|
      @output.puts "  ##{item.id} | #{item.date} | #{item.category} | #{item.formatted_amount} | #{item.description}"
    end

    @output.print "\nПорахувати суму за період? (y/n): "
    return unless %w[y yes т так].include?(read_line&.downcase)

    @output.print 'Дата від (YYYY-MM-DD): '
    from_date = read_line
    @output.print 'Дата до (YYYY-MM-DD): '
    to_date = read_line
    period_sum = @manager.period_total_kopecks(from_date: from_date, to_date: to_date)
    @output.puts "Сума за період #{from_date} .. #{to_date}: #{Expense.format_money(period_sum)}"
  end

  def import_flow
    @output.print 'Шлях до JSON-файлу для імпорту: '
    path = read_line
    return if path.nil? || path.empty?

    imported = @manager.import_from(path)
    @output.puts "Успішно імпортовано записів: #{imported.length}."
  end

  def choose_category(allow_skip:)
    @output.puts 'Оберіть категорію:'
    Expense::CATEGORIES.each_with_index do |cat, idx|
      @output.puts "  #{idx + 1} - #{cat}"
    end
    @output.puts '  Enter - без фільтра' if allow_skip
    @output.print 'Ваш вибір: '
    raw = read_line
    return nil if raw.nil? || (allow_skip && raw.empty?)

    raise ArgumentError, 'Некоректний номер категорії.' unless raw.match?(/\A[1-5]\z/)

    Expense::CATEGORIES[raw.to_i - 1]
  end

  def print_table(items, title)
    @output.puts "\n=== #{title} ==="
    if items.empty?
      @output.puts '(записів немає)'
      return
    end

    @output.puts format('%-4s %-12s %-14s %-14s %s', 'ID', 'Дата', 'Категорія', 'Сума', 'Опис')
    @output.puts '-' * 72
    items.each do |item|
      @output.puts format(
        '%-4d %-12s %-14s %-14s %s',
        item.id, item.date, item.category, item.formatted_amount, item.description
      )
    end
  end

  def read_line
    @input.gets&.strip
  end
end
