# frozen_string_literal: true

require_relative '../lib/validators'
require_relative '../lib/user_validator'

users = [
  {
    name: 'Катерина',
    age: 26,
    email: 'kateryna@domain.ua',
    password: 'StrongPassword9'
  },
  {
    name: 'Ян',
    age: 16,
    email: 'yan.invalid',
    password: 'weak'
  },
  {
    name: 'Тарас',
    age: 19,
    email: 'taras@domain.ua',
    password: 'Taras2026',
    parent_email: 'guardian@domain.ua'
  },
  {
    name: 'Оксана',
    age: 20,
    email: 'oksana@domain.ua',
    password: 'Oksana2026'
  },
  {
    name: 'Віктор',
    age: 21,
    email: 'viktor@domain.ua',
    password: 'Viktor2026'
  },
  {
    name: 'Богдан',
    age: '22',
    email: '   ',
    password: 'nouppercase1'
  }
].freeze

base_rules = Validators.default_rules.freeze

puts 'УНІВЕРСАЛЬНА СИСТЕМА ВАЛІДАЦІЇ КОРИСТУВАЧІВ'
puts '=' * 52

UserValidator.process_users(users) do |user|
  errors = UserValidator.validate_user(user, base_rules)
  puts "\nКористувач: #{user[:name]}"
  puts '-' * 52

  if UserValidator.valid?(errors)
    puts 'Валідацію пройдено успішно.'
  else
    puts 'Знайдено помилки:'
    errors.each do |field, messages|
      messages.each do |msg|
        puts "  #{field}: #{msg}"
      end
    end
  end
end
