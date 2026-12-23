# Лабораторна робота №9 - EventBus

## Опис

Система обробки подій із підтримкою підписки/відписки, фільтрів (Lambda + `all?`), ланцюжка middleware (`reverse_each` + `reduce`), ізольованої обробки помилок (`on_error`), лімітування публікацій через замикання (`RateLimiter.create_rate_limiter`) та збору статистики (`sum` + `to_h`).

## Структура

- `lib/event_bus.rb` - клас `EventBus`.
- `lib/rate_limiter.rb` - модуль `RateLimiter` із замиканням.
- `bin/main.rb` - демонстрація на прикладі подій замовлень.

## Запуск

```bash
ruby lab09/bin/main.rb
```
