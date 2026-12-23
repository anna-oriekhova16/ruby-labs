# frozen_string_literal: true

require 'fileutils'
require 'json'
require 'tempfile'
require_relative 'expense'

class ExpenseStorage
  class StorageError < StandardError; end

  REQUIRED_FIELDS = %w[id date amount_kopecks category description].freeze
  IMPORT_REQUIRED_FIELDS = %w[date amount_kopecks category description].freeze

  def initialize(file_path)
    @file_path = File.expand_path(file_path)
  end

  def load_expenses
    return [] unless File.exist?(@file_path)

    content = File.read(@file_path, encoding: 'UTF-8').strip
    return [] if content.empty?

    raw_data = parse_json_array(content, @file_path)
    seen_ids = {}
    raw_data.each_with_index.map do |entry, idx|
      expense = build_expense_from_hash(entry, idx + 1, require_id: true)
      if seen_ids.key?(expense.id)
        raise StorageError, "Виявлено дубльований ID #{expense.id} у файлі #{@file_path}."
      end

      seen_ids[expense.id] = true
      expense
    end
  end

  def load_for_import(import_path)
    expanded = File.expand_path(import_path)
    raise StorageError, "Файл для імпорту не знайдено: #{expanded}." unless File.exist?(expanded)

    content = File.read(expanded, encoding: 'UTF-8').strip
    raise StorageError, 'Файл для імпорту порожній.' if content.empty?

    raw_data = parse_json_array(content, expanded)
    raw_data.each_with_index.map do |entry, idx|
      validate_hash_keys(entry, IMPORT_REQUIRED_FIELDS, idx + 1)
      {
        date: entry['date'],
        amount_kopecks: entry['amount_kopecks'],
        category: entry['category'],
        description: entry['description']
      }
    end
  rescue Errno::ENOENT, Errno::EACCES => e
    raise StorageError, "Помилка читання файлу: #{e.message}"
  end

  def save_expenses(expenses)
    dir = File.dirname(@file_path)
    FileUtils.mkdir_p(dir)

    payload = JSON.pretty_generate(expenses.map(&:to_h)) + "\n"
    temp = Tempfile.new(['expenses_', '.json'], dir)
    begin
      temp.binmode
      temp.write(payload.encode('UTF-8'))
      temp.flush
      temp.close
      File.rename(temp.path, @file_path)
    ensure
      temp.close unless temp.closed?
      temp.unlink if File.exist?(temp.path)
    end
  rescue StandardError => e
    raise StorageError, "Не вдалося зберегти дані у #{@file_path}: #{e.message}"
  end

  private

  def parse_json_array(content, path)
    data = JSON.parse(content)
    unless data.is_a?(Array)
      raise StorageError, "Файл #{path} має містити JSON-масив записів."
    end

    data
  rescue JSON::ParserError => e
    raise StorageError, "Пошкоджений JSON у файлі #{path}: #{e.message}"
  end

  def validate_hash_keys(entry, required, position)
    unless entry.is_a?(Hash)
      raise StorageError, "Запис №#{position} має бути JSON-об'єктом."
    end

    missing = required.reject { |key| entry.key?(key) }
    unless missing.empty?
      raise StorageError, "У записі №#{position} відсутні поля: #{missing.join(', ')}."
    end
  end

  def build_expense_from_hash(entry, position, require_id:)
    validate_hash_keys(entry, require_id ? REQUIRED_FIELDS : IMPORT_REQUIRED_FIELDS, position)

    Expense.new(
      id: entry['id'],
      date: entry['date'],
      amount_kopecks: entry['amount_kopecks'],
      category: entry['category'],
      description: entry['description']
    )
  rescue ArgumentError => e
    raise StorageError, "Некоректний запис №#{position}: #{e.message}"
  end
end
