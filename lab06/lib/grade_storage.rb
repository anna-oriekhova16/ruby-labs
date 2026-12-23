# frozen_string_literal: true

require 'csv'
require 'fileutils'
require 'tempfile'
require_relative 'grade'

class GradeStorage
  class ReadError < StandardError; end
  class WriteError < StandardError; end
  class DataError < StandardError; end

  HEADERS = %w[name subject grade].freeze

  def initialize(file_path)
    @file_path = File.expand_path(file_path)
  end

  def load
    raise ReadError, "Файл не знайдено: #{@file_path}" unless File.exist?(@file_path)

    content = File.read(@file_path, encoding: 'UTF-8')
    return [] if content.strip.empty?

    table = CSV.parse(content, headers: true)
    validate_headers!(table.headers)

    table.each_with_index.map do |row, idx|
      line_no = idx + 2
      unless row.length == HEADERS.length
        raise DataError, "Рядок #{line_no}: очікується #{HEADERS.length} колонки."
      end

      build_grade(row, line_no)
    end
  rescue CSV::MalformedCSVError => e
    raise DataError, "Пошкоджений CSV-файл: #{e.message}"
  rescue Errno::ENOENT, Errno::EACCES, IOError => e
    raise ReadError, "Помилка читання файлу #{@file_path}: #{e.message}"
  end

  def save(grades)
    dir = File.dirname(@file_path)
    FileUtils.mkdir_p(dir)

    csv_text = CSV.generate(encoding: 'UTF-8') do |csv|
      csv << HEADERS
      grades.each { |item| csv << item.to_row }
    end

    temp = Tempfile.new(['grades_', '.csv'], dir)
    begin
      temp.set_encoding('UTF-8')
      temp.write(csv_text)
      temp.flush
      temp.close
      File.rename(temp.path, @file_path)
    ensure
      temp.close unless temp.closed?
      temp.unlink if File.exist?(temp.path)
    end
  rescue StandardError => e
    raise WriteError, "Помилка запису у файл #{@file_path}: #{e.message}"
  end

  def save_report(report_path, text)
    expanded = File.expand_path(report_path)
    dir = File.dirname(expanded)
    FileUtils.mkdir_p(dir)
    File.write(expanded, text, encoding: 'UTF-8')
  rescue StandardError => e
    raise WriteError, "Не вдалося зберегти звіт #{expanded}: #{e.message}"
  end

  private

  def validate_headers!(headers)
    normalized = Array(headers).map { |h| h.to_s.strip.downcase }
    unless normalized == HEADERS
      raise DataError, "Некоректні заголовки CSV. Очікується: #{HEADERS.join(',')}."
    end
  end

  def build_grade(row, line_no)
    name = row['name']
    subject = row['subject']
    raw_score = row['grade']

    score = Grade.parse_score(raw_score)
    Grade.new(name: name, subject: subject, grade: score)
  rescue ArgumentError => e
    raise DataError, "Рядок #{line_no}: #{e.message}"
  end
end
