# frozen_string_literal: true

require_relative 'validators'

module UserValidator
  module_function

  def validate(value, rules)
    rules.map { |rule| rule.call(value) }.compact
  end

  def conditional_rules(user, validators)
    if Validators::PARENT_EMAIL_REQUIRED.call(user)
      validators.merge(parent_email: [Validators::EMAIL_VALIDATOR])
    else
      validators
    end
  end

  def validate_user(user, validators)
    active_rules = conditional_rules(user, validators)
    active_rules.each_with_object({}) do |(field, rules), errors|
      field_errors = validate(user[field], rules)
      errors[field] = field_errors unless field_errors.empty?
    end
  end

  def valid?(errors)
    errors.values.all?(&:empty?)
  end

  def process_users(users)
    raise ArgumentError, 'Необхідно передати блок для обробки користувачів.' unless block_given?

    users.each { |user| yield(user) }
  end
end
