# Ruby Labs

Лабораторні та практичні роботи з дисципліни «Стек технологій програмування» (мова Ruby).

Усі роботи виконані на стандартній бібліотеці Ruby без сторонніх гемів.

## Список робіт

- [lab01](./lab01) - базові завдання: статистика слів (`word_stats`), гра «Вгадай число», гра «Камінь, ножиці, папір».
- [lab02](./lab02) - розрізання пирога з родзинками (`cut_cake`, backtracking).
- [lab03](./lab03) - консольна гра «Судоку» 4x4 (три рівні складності) і 9x9.
- [lab04](./lab04) - консольна гра «Морський бій» 10x10 (ООП, кілька файлів, власні помилки).
- [lab05](./lab05) - `ExpenseTracker`: облік витрат зі збереженням у JSON, суми у копійках, імпорт, статистика.
- [lab06](./lab06) - `StudentPerformanceApp`: аналіз успішності студентів із CSV, пошук, CRUD, звіт у `report.txt`.
- [lab07](./lab07) - `OrderProcessingSystem`: фільтрація замовлень, знижки і статистика (`Block`, `Proc`, `Lambda`, `Rational`).
- [lab08](./lab08) - `UserValidationSystem`: перевірка даних користувачів, замикання, умовна валідація `parent_email`.
- [lab09](./lab09) - `EventBus`: підписки, фільтри, middleware, обробка помилок, rate limiter, статистика.
- [template_method_reports](./template_method_reports) - демонстрація патерна «Шаблонний метод» (генератор звітів у форматах Text, Markdown, HTML і CSV).
- [practical_test](./practical_test) - практична задача `Inventory`: підрахунок вартості товарів із JSON і коди завершення `0` / `2` / `3`.

## Запуск

Потрібен Ruby 2.6+.

```bash
ruby lab01/task1_word_stats.rb
ruby lab01/task2_guess_number.rb
ruby lab01/task3_rock_paper_scissors.rb
ruby lab02/main.rb
ruby lab03/main.rb
ruby lab04/main.rb
ruby lab05/bin/main.rb
ruby lab06/bin/main.rb
ruby lab07/bin/main.rb
ruby lab08/bin/main.rb
ruby lab09/bin/main.rb
ruby template_method_reports/main.rb
ruby practical_test/inventory/bin/report.rb
```
