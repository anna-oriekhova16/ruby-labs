# frozen_string_literal: true

require_relative 'grade'
require_relative 'grade_analyzer'
require_relative 'grade_storage'

class StudentPerformanceApp
  def initialize(csv_path:, report_path:, input: $stdin, output: $stdout)
    @storage = GradeStorage.new(csv_path)
    @report_path = report_path
    @input = input
    @output = output
    @grades = @storage.load
  end

  def run
    loop do
      print_menu
      choice = read_line
      break if choice.nil? || choice == '0'

      dispatch(choice)
    rescue ArgumentError, GradeStorage::WriteError => e
      @output.puts "Помилка: #{e.message}"
    end

    @output.puts 'Застосунок завершив роботу.'
  end

  private

  def analyzer
    GradeAnalyzer.new(@grades)
  end

  def print_menu
    @output.puts "\n=== АНАЛІЗ УСПІШНОСТІ СТУДЕНТІВ ==="
    @output.puts '1 - Показати всіх студентів та оцінки'
    @output.puts '2 - Середній бал кожного студента'
    @output.puts '3 - Студенти з найвищим та найнижчим середнім балом'
    @output.puts '4 - Середній бал за предметами'
    @output.puts '5 - Пошук студента за іменем'
    @output.puts '6 - Додати нову оцінку'
    @output.puts '7 - Редагувати оцінку'
    @output.puts '8 - Видалити оцінку'
    @output.puts '9 - Зберегти статистичний звіт (report.txt)'
    @output.puts '0 - Вихід'
    @output.print 'Ваш вибір: '
  end

  def dispatch(choice)
    case choice
    when '1' then show_all
    when '2' then show_student_averages
    when '3' then show_extremes
    when '4' then show_subject_averages
    when '5' then search_student
    when '6' then add_grade
    when '7' then edit_grade
    when '8' then delete_grade
    when '9' then export_report
    else @output.puts 'Оберіть пункт меню від 0 до 9.'
    end
  end

  def show_all
    groups = analyzer.grouped_by_student
    if groups.empty?
      @output.puts 'Список оцінок порожній.'
      return
    end

    groups.each do |name, items|
      list = items.map { |g| "#{g.subject}: #{g.grade}" }.join(', ')
      @output.puts "#{name} -> #{list}"
    end
  end

  def show_student_averages
    averages = analyzer.student_averages
    if averages.empty?
      @output.puts 'Список оцінок порожній.'
      return
    end

    averages.each do |name, avg|
      @output.puts format('%-18s %.2f', name, avg)
    end
  end

  def show_extremes
    current = analyzer
    top = current.top_students
    if top.empty?
      @output.puts 'Список оцінок порожній.'
      return
    end

    bottom = current.bottom_students
    @output.puts format('Найвищий середній бал (%.2f): %s', top.values.first, top.keys.join(', '))
    @output.puts format('Найнижчий середній бал (%.2f): %s', bottom.values.first, bottom.keys.join(', '))
  end

  def show_subject_averages
    averages = analyzer.subject_averages
    if averages.empty?
      @output.puts 'Список оцінок порожній.'
      return
    end

    averages.each do |subject, avg|
      @output.puts format('%-20s %.2f', subject, avg)
    end
  end

  def search_student
    @output.print "Введіть ім'я (або частину імені): "
    query = read_line
    matches = analyzer.search_by_name(query)
    if matches.empty?
      @output.puts 'Студентів за таким запитом не знайдено.'
      return
    end

    matches.each do |name, list|
      details = list.map { |g| "#{g.subject}: #{g.grade}" }.join(', ')
      avg = list.sum(&:grade).to_f / list.length
      @output.puts format('%s (середній: %.2f) - %s', name, avg, details)
    end
  end

  def add_grade
    @output.print "Ім'я студента: "
    name = read_line
    @output.print 'Предмет: '
    subject = read_line
    @output.print 'Оцінка (0..100): '
    raw_score = read_line

    record = Grade.new(name: name.to_s, subject: subject.to_s, grade: raw_score)
    candidate = @grades + [record]
    persist(candidate)
    @output.puts 'Оцінку додано та збережено.'
  end

  def edit_grade
    index = select_grade_index('редагування')
    return if index.nil?

    current = @grades[index]
    @output.print "Нова оцінка для #{current.name} / #{current.subject} (поточна #{current.grade}): "
    raw_score = read_line
    updated = Grade.new(name: current.name, subject: current.subject, grade: raw_score)

    candidate = @grades.dup
    candidate[index] = updated
    persist(candidate)
    @output.puts 'Оцінку оновлено.'
  end

  def delete_grade
    index = select_grade_index('видалення')
    return if index.nil?

    target = @grades[index]
    @output.print "Підтвердити видалення (#{target.name}, #{target.subject}: #{target.grade})? (y/n): "
    return unless %w[y yes т так].include?(read_line&.downcase)

    candidate = @grades.dup
    candidate.delete_at(index)
    persist(candidate)
    @output.puts 'Запис видалено.'
  end

  def export_report
    report = analyzer.build_report
    @storage.save_report(@report_path, report)
    @output.puts "Звіт успішно збережено у #{@report_path}."
  end

  def select_grade_index(action_label)
    if @grades.empty?
      @output.puts 'Список оцінок порожній.'
      return nil
    end

    @output.puts "Оберіть запис для #{action_label} (0 - скасувати):"
    @grades.each_with_index do |item, idx|
      @output.puts "  #{idx + 1}. #{item.name} | #{item.subject} | #{item.grade}"
    end
    @output.print 'Номер запису: '
    raw = read_line
    return nil if raw.nil? || raw == '0'

    raise ArgumentError, 'Некоректний номер запису.' unless raw.match?(/\A\d+\z/)

    num = raw.to_i
    raise ArgumentError, 'Номер запису поза межами списку.' unless num.between?(1, @grades.length)

    num - 1
  end

  def persist(updated)
    @storage.save(updated)
    @grades = updated
  end

  def read_line
    @input.gets&.strip
  end
end
