# frozen_string_literal: true

require_relative 'report_generator'

class MarkdownReportGenerator < ReportGenerator
  protected

  def format_header(title)
    "# #{title}\n"
  end

  def format_body(rows)
    header = "| Товар | К-сть | Ціна | Сума |\n|---|---:|---:|---:|"
    body_lines = rows.map do |row|
      subtotal = row[:quantity] * row[:price_kopecks]
      "| #{row[:item]} | #{row[:quantity]} | #{format_uah(row[:price_kopecks])} | #{format_uah(subtotal)} |"
    end
    ([header] + body_lines).join("\n")
  end

  def format_summary(stats)
    "\n**Підсумок:** позицій - #{stats[:positions]}, одиниць - #{stats[:total_units]}, разом - **#{format_uah(stats[:total_kopecks])}**"
  end

  def format_footer
    "\n---"
  end
end
