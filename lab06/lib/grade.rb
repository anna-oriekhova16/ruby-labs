# frozen_string_literal: true

class Grade
  attr_reader :name, :subject, :grade

  def initialize(name:, subject:, grade:)
    @name = validate_text(name, "Ім'я студента")
    @subject = validate_text(subject, 'Назва предмета')
    @grade = validate_grade(grade)
  end

  def to_row
    [@name, @subject, @grade.to_s]
  end

  def self.parse_score(raw)
    text = raw.to_s.strip
    raise ArgumentError, 'Оцінка має бути цілим числом від 0 до 100.' unless text.match?(/\A\d+\z/)

    score = Integer(text, 10)
    unless score.between?(0, 100)
      raise ArgumentError, 'Оцінка має бути в діапазоні від 0 до 100 включно.'
    end

    score
  end

  private

  def validate_text(value, label)
    raise ArgumentError, "#{label} має бути рядком." unless value.is_a?(String)

    cleaned = value.strip
    raise ArgumentError, "#{label} не може бути порожнім." if cleaned.empty?

    cleaned
  end

  def validate_grade(value)
    score = value.is_a?(Integer) ? value : self.class.parse_score(value)
    unless score.between?(0, 100)
      raise ArgumentError, 'Оцінка має бути цілим числом від 0 до 100.'
    end

    score
  end
end
