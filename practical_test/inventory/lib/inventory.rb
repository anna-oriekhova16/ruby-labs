# frozen_string_literal: true

require 'json'

module Inventory
  class Error < StandardError; end
  class ReadError < Error; end
  class DataError < Error; end

  REQUIRED_KEYS = %w[name price_kopecks quantity].freeze

  module_function

  def load(path)
    raw = File.read(path, encoding: 'UTF-8')
    parsed = JSON.parse(raw)
    unless parsed.is_a?(Array)
      raise DataError, 'Кореневий елемент JSON має бути масивом товарів.'
    end

    parsed.each_with_index.map { |entry, idx| validate_item(entry, idx + 1) }
  rescue Errno::ENOENT, Errno::EACCES, IOError => e
    raise ReadError, "Не вдалося прочитати файл #{path}: #{e.message}"
  rescue JSON::ParserError => e
    raise DataError, "Некоректний JSON у файлі #{path}: #{e.message}"
  end

  def total(items)
    unless items.is_a?(Array)
      raise DataError, 'Очікується масив товарів.'
    end

    items.each_with_index.sum do |item, idx|
      validated = validate_item(item, idx + 1)
      validated['price_kopecks'] * validated['quantity']
    end
  end

  def format_uah(kopecks)
    whole, cents = kopecks.divmod(100)
    format('%d.%02d грн', whole, cents)
  end

  def validate_item(entry, position)
    unless entry.is_a?(Hash)
      raise DataError, "Запис #{position} має бути об'єктом JSON."
    end

    missing = REQUIRED_KEYS.reject { |key| entry.key?(key) }
    unless missing.empty?
      raise DataError, "У записі #{position} відсутні обов'язкові поля: #{missing.join(', ')}."
    end

    name = entry['name']
    unless name.is_a?(String) && !name.strip.empty?
      raise DataError, "Некоректна назва товару у записі #{position}."
    end

    price = entry['price_kopecks']
    unless price.is_a?(Integer) && price >= 0
      raise DataError, "Некоректна ціна у записі #{position}."
    end

    quantity = entry['quantity']
    unless quantity.is_a?(Integer) && quantity >= 0
      raise DataError, "Некоректна кількість у записі #{position}."
    end

    {
      'name' => name.strip,
      'price_kopecks' => price,
      'quantity' => quantity
    }
  end
  private_class_method :validate_item
end
