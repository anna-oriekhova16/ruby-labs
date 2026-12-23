# frozen_string_literal: true

require 'date'

class Expense
  CATEGORIES = %w[food transport study entertainment other].freeze
  MAX_DESCRIPTION_LENGTH = 200

  attr_reader :id, :date, :amount_kopecks, :category, :description

  def initialize(id:, date:, amount_kopecks:, category:, description:)
    @id = validate_id(id)
    @date = validate_date(date)
    @amount_kopecks = validate_amount(amount_kopecks)
    @category = validate_category(category)
    @description = validate_description(description)
  end

  def self.format_money(kopecks)
    whole, cents = kopecks.divmod(100)
    format('%d.%02d грн', whole, cents)
  end

  def self.parse_amount_to_kopecks(raw)
    text = raw.to_s.strip.tr(',', '.')
    unless text.match?(/\A\d+(?:\.\d{1,2})?\z/)
      raise ArgumentError, 'Сума має бути додатним числом (до 2 знаків після крапки).'
    end

    parts = text.split('.')
    whole = parts[0].to_i
    fraction = (parts[1] || '').ljust(2, '0').to_i
    total = whole * 100 + fraction
    raise ArgumentError, 'Сума має бути більшою за нуль.' unless total.positive?

    total
  end

  def self.parse_date(raw)
    text = raw.to_s.strip
    unless text.match?(/\A\d{4}-\d{2}-\d{2}\z/)
      raise ArgumentError, 'Дата має бути у форматі YYYY-MM-DD.'
    end

    Date.strptime(text, '%Y-%m-%d').strftime('%Y-%m-%d')
  rescue ArgumentError
    raise ArgumentError, "Некоректна календарна дата: #{text}."
  end

  def formatted_amount
    self.class.format_money(@amount_kopecks)
  end

  def to_h
    {
      'id' => @id,
      'date' => @date,
      'amount_kopecks' => @amount_kopecks,
      'category' => @category,
      'description' => @description
    }
  end

  private

  def validate_id(id)
    raise ArgumentError, 'ID має бути додатним цілим числом.' unless id.is_a?(Integer) && id.positive?

    id
  end

  def validate_date(date)
    self.class.parse_date(date)
  end

  def validate_amount(amount)
    unless amount.is_a?(Integer) && amount.positive?
      raise ArgumentError, 'Сума в копійках має бути додатним цілим числом.'
    end

    amount
  end

  def validate_category(category)
    value = category.to_s.strip.downcase
    unless CATEGORIES.include?(value)
      raise ArgumentError, "Невідома категорія '#{category}'. Доступні: #{CATEGORIES.join(', ')}."
    end

    value
  end

  def validate_description(description)
    raise ArgumentError, 'Опис має бути рядком.' unless description.is_a?(String)

    cleaned = description.strip
    raise ArgumentError, 'Опис не може бути порожнім.' if cleaned.empty?
    if cleaned.length > MAX_DESCRIPTION_LENGTH
      raise ArgumentError, "Опис не може перевищувати #{MAX_DESCRIPTION_LENGTH} символів."
    end

    cleaned
  end
end
