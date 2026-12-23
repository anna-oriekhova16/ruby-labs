# frozen_string_literal: true

require_relative 'report_generator'

class TextReportGenerator < ReportGenerator
  protected

  def format_header(title)
    line = '=' * 56
    "#{line}\n#{title.upcase}\n#{line}"
  end

  def format_body(rows)
    return '(позиції відсутні)' if rows.empty?

    header = format('%-24s %6s %12s %12s', 'Товар', 'К-сть', 'Ціна', 'Сума')
    sep = '-' * 56
    body_lines = rows.map do |row|
      subtotal = row[:quantity] * row[:price_kopecks]
      format('%-24s %6d %12s %12s', row[:item], row[:quantity], format_uah(row[:price_kopecks]), format_uah(subtotal))
    end
    ([header, sep] + body_lines).join("\n")
  end

  def format_summary(stats)
    "#{('-' * 56)}\nПозицій: #{stats[:positions]} | Одиниць: #{stats[:total_units]} | Разом: #{format_uah(stats[:total_kopecks])}"
  end

  def format_footer
    '=' * 56
  end
end
