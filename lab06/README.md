# Лабораторна робота №6 - StudentPerformanceApp

## Опис

Консольний застосунок для аналізу успішності студентів із CSV-файлом у кодуванні UTF-8.

## Структура

- `bin/main.rb` - точка входу.
- `lib/grade.rb` - модель запису оцінки та валідація.
- `lib/grade_storage.rb` - читання/атомарний запис CSV через `Tempfile`, власні винятки `ReadError`, `WriteError`, `DataError`.
- `lib/grade_analyzer.rb` - аналіз успішності та формування звіту.
- `lib/student_performance_app.rb` - консольний інтерфейс.
- `data/students.csv` - початкові дані.

## Запуск

```bash
ruby lab06/bin/main.rb
```
