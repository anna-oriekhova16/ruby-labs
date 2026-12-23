# frozen_string_literal: true

class ReportGenerator
  # Шаблонний метод
  def generate(title:, rows:)
    validate_input!(title, rows)
    normalized_title = title.strip

    parts = []
    parts << format_header(normalized_title)
    parts << format_body(rows)

    if include_summary?
      stats = compute_summary(rows)
      summary_block = format_summary(stats)
      parts << summary_block unless summary_block.nil? || summary_block.empty?
    end

    parts << format_footer
    output = parts.reject(&:empty?).join("\n")
    post_process(output)
  end

  protected

  # Абстрактні кроки для реалізації у підкласах
  def format_header(_title)
    raise NotImplementedError, "#{self.class} повинен реалізувати метод #format_header"
  end

  def format_body(_rows)
    raise NotImplementedError, "#{self.class} повинен реалізувати метод #format_body"
  end

  def format_footer
    raise NotImplementedError, "#{self.class} повинен реалізувати метод #format_footer"
  end

  # Опціональні методи (хуки)
  def include_summary?
    true
  end

  def format_summary(_stats)
    ''
  end

  def post_process(output)
    output
  end

  private

  def validate_input!(title, rows)
    unless title.is_a?(String) && !title.strip.empty?
      raise ArgumentError, 'Заголовок звіту має бути непорожнім рядком.'
    end

    unless rows.is_a?(Array) && rows.all? { |row| valid_row?(row) }
      raise ArgumentError, 'Рядки звіту мають бути масивом хешів із ключами :item, :quantity та :price_kopecks.'
    end
  end

  def valid_row?(row)
    return false unless row.is_a?(Hash)

    row[:item].is_a?(String) && !row[:item].strip.empty? &&
      row[:quantity].is_a?(Integer) && row[:quantity] >= 0 &&
      row[:price_kopecks].is_a?(Integer) && row[:price_kopecks] >= 0
  end

  def compute_summary(rows)
    total_units = rows.sum { |row| row[:quantity] }
    total_kopecks = rows.sum { |row| row[:quantity] * row[:price_kopecks] }
    {
      positions: rows.length,
      total_units: total_units,
      total_kopecks: total_kopecks
    }
  end

  def format_uah(kopecks)
    whole, cents = kopecks.divmod(100)
    format('%d.%02d грн', whole, cents)
  end
end
