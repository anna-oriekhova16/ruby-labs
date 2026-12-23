# frozen_string_literal: true

require 'csv'
require_relative 'report_generator'

class CsvReportGenerator < ReportGenerator
  protected

  def format_header(_title)
    CSV.generate_line(%w[item quantity price_uah subtotal_uah]).chomp
  end

  def format_body(rows)
    rows.map do |row|
      subtotal = row[:quantity] * row[:price_kopecks]
      CSV.generate_line([
        row[:item],
        row[:quantity],
        decimal_uah(row[:price_kopecks]),
        decimal_uah(subtotal)
      ]).chomp
    end.join("\n")
  end

  # Для CSV підсумковий текстовий блок не додається
  def include_summary?
    false
  end

  def format_footer
    ''
  end

  def post_process(output)
    "#{output}\n"
  end

  private

  def decimal_uah(kopecks)
    whole, cents = kopecks.divmod(100)
    format('%d.%02d', whole, cents)
  end
end
