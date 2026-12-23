# frozen_string_literal: true

require 'cgi'
require_relative 'report_generator'

class HtmlReportGenerator < ReportGenerator
  protected

  def format_header(title)
    "<section>\n  <h2>#{CGI.escapeHTML(title)}</h2>"
  end

  def format_body(rows)
    head = "  <table>\n    <thead><tr><th>Товар</th><th>К-сть</th><th>Ціна</th><th>Сума</th></tr></thead>\n    <tbody>"
    items = rows.map do |row|
      subtotal = row[:quantity] * row[:price_kopecks]
      name = CGI.escapeHTML(row[:item])
      "      <tr><td>#{name}</td><td>#{row[:quantity]}</td><td>#{format_uah(row[:price_kopecks])}</td><td>#{format_uah(subtotal)}</td></tr>"
    end
    ([head] + items + ['    </tbody>', '  </table>']).join("\n")
  end

  def format_summary(stats)
    "  <p><strong>Разом:</strong> #{stats[:total_units]} од. на суму #{format_uah(stats[:total_kopecks])}</p>"
  end

  def format_footer
    '</section>'
  end
end
