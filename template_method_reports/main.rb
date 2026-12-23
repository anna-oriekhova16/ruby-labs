# frozen_string_literal: true

require_relative 'text_report_generator'
require_relative 'markdown_report_generator'
require_relative 'html_report_generator'
require_relative 'csv_report_generator'

sales_data = [
  { item: 'Клавіатура механічна', quantity: 2, price_kopecks: 245_000 },
  { item: 'Миша бездротова', quantity: 4, price_kopecks: 89_500 },
  { item: 'USB-C хаб', quantity: 3, price_kopecks: 120_000 }
].freeze

title = 'Звіт про продажі за тиждень'

generators = [
  ['TEXT', TextReportGenerator.new],
  ['MARKDOWN', MarkdownReportGenerator.new],
  ['HTML', HtmlReportGenerator.new],
  ['CSV', CsvReportGenerator.new]
]

puts '=== ДЕМОНСТРАЦІЯ ПАТЕРНА «ШАБЛОННИЙ МЕТОД» (TEMPLATE METHOD) ==='

generators.each do |label, generator|
  puts "\n>>> Формат: #{label} <<<"
  puts generator.generate(title: title, rows: sales_data)
end
