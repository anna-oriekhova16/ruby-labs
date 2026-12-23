# Лабораторна робота №7 - OrderProcessingSystem

## Опис

Система обробки замовлень інтернет-магазину з використанням `Block`, `Lambda`, `Proc`, методів колекцій (`select`, `map`, `reduce`, `each`) та точних обчислень через `Rational`. Початкові дані залишаються незмінними.

## Структура

- `lib/discount_rules.rb` - правила знижок (Lambda).
- `lib/order_processor.rb` - фільтрація (Block), застосування знижки, обробка (Proc), форматування сум.
- `lib/order_statistics.rb` - розрахунок статистики за оплаченими замовленнями.
- `bin/main.rb` - демонстрація роботи.

## Запуск

```bash
ruby lab07/bin/main.rb
```
