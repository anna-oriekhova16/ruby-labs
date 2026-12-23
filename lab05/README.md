# Лабораторна робота №5 - ExpenseTracker

## Опис

Консольний застосунок для обліку особистих витрат зі збереженням у форматі JSON. Усі грошові суми зберігаються у цілих копійках без використання `Float`.

## Структура

- `bin/main.rb` - точка входу.
- `lib/expense.rb` - модель витрати та валідація полів.
- `lib/expense_storage.rb` - читання/атомарний запис через `Tempfile` та підготовка імпорту.
- `lib/expense_manager.rb` - бізнес-логіка (CRUD, фільтрація, статистика, атомарний імпорт).
- `lib/expense_tracker.rb` - консольний інтерфейс.
- `data/` - робочий файл `expenses.json` та приклади для імпорту (`sample_valid_import.json`, `sample_invalid_import.json`).

## Запуск

```bash
ruby lab05/bin/main.rb
```
