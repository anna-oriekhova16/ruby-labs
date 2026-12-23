# Практичне завдання - Inventory

Програма для обчислення загальної вартості товарів із JSON-файлу у цілих копійках (без `Float`).

## Коди завершення

- `0` - успішне виконання (вивід у форматі `XXX.XX грн`);
- `2` - `Inventory::DataError` (некоректний синтаксис JSON або невалідні дані);
- `3` - `Inventory::ReadError` (файл відсутній або недоступний для читання).

## Запуск

```bash
ruby practical_test/inventory/bin/report.rb
ruby practical_test/inventory/bin/report.rb шлях/до/products.json
```
