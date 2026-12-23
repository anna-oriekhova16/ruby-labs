# frozen_string_literal: true

require_relative '../lib/student_performance_app'

csv_path = File.expand_path('../data/students.csv', __dir__)
report_path = File.expand_path('../report.txt', __dir__)

begin
  StudentPerformanceApp.new(csv_path: csv_path, report_path: report_path).run
rescue GradeStorage::ReadError, GradeStorage::DataError, GradeStorage::WriteError => e
  warn "Помилка роботи з даними: #{e.message}"
  exit 1
end
