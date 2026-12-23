# frozen_string_literal: true

module Validators
  EMAIL_REGEX = /\A[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}\z/.freeze

  module_function

  def create_min_length_validator(length)
    raise ArgumentError, 'Мінімальна довжина має бути невід\'ємним цілим числом.' unless length.is_a?(Integer) && length >= 0

    lambda do |value|
      return "Мінімальна довжина - #{length} символів" unless value.is_a?(String) && value.length >= length

      nil
    end
  end

  NAME_VALIDATOR = lambda do |value|
    unless value.is_a?(String) && value.strip.length.between?(3, 30)
      "Ім'я повинно містити від 3 до 30 символів"
    end
  end

  AGE_VALIDATOR = lambda do |value|
    unless value.is_a?(Integer) && value.between?(18, 100)
      'Вік повинен бути цілим числом від 18 до 100'
    end
  end

  EMAIL_VALIDATOR = lambda do |value|
    if !value.is_a?(String) || value.strip.empty?
      "Email є обов'язковим"
    elsif !value.strip.match?(EMAIL_REGEX)
      'Некоректний формат email'
    end
  end

  PASSWORD_LENGTH_VALIDATOR = create_min_length_validator(8)

  PASSWORD_DIGIT_VALIDATOR = lambda do |value|
    unless value.is_a?(String) && value.match?(/\d/)
      'Пароль повинен містити хоча б одну цифру'
    end
  end

  PASSWORD_UPPERCASE_VALIDATOR = lambda do |value|
    unless value.is_a?(String) && value.match?(/\p{Lu}/)
      'Пароль повинен містити хоча б одну велику літеру'
    end
  end

  PARENT_EMAIL_REQUIRED = proc do |user|
    user[:age].is_a?(Integer) && user[:age] < 21
  end

  def default_rules
    {
      name: [NAME_VALIDATOR],
      age: [AGE_VALIDATOR],
      email: [EMAIL_VALIDATOR],
      password: [
        PASSWORD_LENGTH_VALIDATOR,
        PASSWORD_DIGIT_VALIDATOR,
        PASSWORD_UPPERCASE_VALIDATOR
      ]
    }
  end
end
