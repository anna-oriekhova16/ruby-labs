# Лабораторна робота №8 - UserValidationSystem

## Опис

Універсальна система валідації даних користувачів із використанням `Lambda`, `Proc`, `Closure`, `Block` (`yield`) та незалежного збору всіх помилок без модифікації початкових даних.

## Структура

- `lib/validators.rb` - набір правил перевірки (Lambda), замикання `create_min_length_validator` та умова `PARENT_EMAIL_REQUIRED` (Proc).
- `lib/user_validator.rb` - методи `validate`, `conditional_rules`, `validate_user`, `process_users`.
- `bin/main.rb` - демонстраційний запуск.

## Запуск

```bash
ruby lab08/bin/main.rb
```
