# frozen_string_literal: true

class GradeAnalyzer
  def initialize(grades)
    @grades = grades
  end

  def grouped_by_student
    @grades.group_by(&:name)
  end

  def grouped_by_subject
    @grades.group_by(&:subject)
  end

  def student_averages
    grouped_by_student.transform_values { |list| average_of(list) }
  end

  def subject_averages
    grouped_by_subject.transform_values { |list| average_of(list) }
  end

  def overall_average
    average_of(@grades)
  end

  def top_students
    select_extreme_students(:max)
  end

  def bottom_students
    select_extreme_students(:min)
  end

  def search_by_name(query)
    needle = query.to_s.strip.downcase
    return {} if needle.empty?

    grouped_by_student.select { |name, _| name.downcase.include?(needle) }
  end

  def build_report
    lines = []
    lines << '========================================'
    lines << 'ЗВІТ ПРО УСПІШНІСТЬ СТУДЕНТІВ'
    lines << '========================================'
    lines << "Кількість студентів: #{grouped_by_student.size}"
    lines << "Кількість предметів: #{grouped_by_subject.size}"
    lines << "Кількість оцінок: #{@grades.size}"

    if @grades.empty?
      lines << 'Дані відсутні.'
      return lines.join("\n") + "\n"
    end

    lines << format('Загальний середній бал: %.2f', overall_average)
    lines << ''
    lines << '--- Оцінки та середні бали студентів ---'
    student_averages.each do |name, avg|
      details = grouped_by_student[name].map { |g| "#{g.subject}: #{g.grade}" }.join(', ')
      lines << format('%s (середній: %.2f) - %s', name, avg, details)
    end

    lines << ''
    lines << '--- Середні бали за предметами ---'
    subject_averages.each do |subject, avg|
      lines << format('%s: %.2f', subject, avg)
    end

    lines << ''
    top = top_students
    bottom = bottom_students
    top_names = top.keys.join(', ')
    bottom_names = bottom.keys.join(', ')
    lines << format('Найвищий середній бал (%.2f): %s', top.values.first, top_names)
    lines << format('Найнижчий середній бал (%.2f): %s', bottom.values.first, bottom_names)
    lines.join("\n") + "\n"
  end

  private

  def average_of(list)
    return 0.0 if list.empty?

    list.sum(&:grade).to_f / list.length
  end

  def select_extreme_students(mode)
    averages = student_averages
    return {} if averages.empty?

    target = mode == :max ? averages.values.max : averages.values.min
    averages.select { |_, avg| (avg - target).abs < 1e-9 }
  end
end
