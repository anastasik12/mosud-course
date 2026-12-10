-- Практическая работа №14. EXPLAIN ANALYZE и оптимизация запросов
-- Денисова Анастасия Андреевна, ИНБО-21-23. Вариант 1.

-- Задание 1. Исходный запрос: функция DATE применяется к столбцу даты покупки.
DROP INDEX IF EXISTS olist.mosud_lab14_purchase_idx;
ANALYZE olist.orders;
SELECT * FROM olist.orders
WHERE DATE(order_purchase_timestamp) = DATE '2018-05-10';

-- Задания 2–3. Получаем исходный план, оценки строк и фактические показатели.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE DATE(order_purchase_timestamp) = DATE '2018-05-10';

-- Задание 4. Заменяем функцию полуинтервалом: от начала дня до начала следующего.
SELECT * FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
  AND order_purchase_timestamp < TIMESTAMP '2018-05-11';

-- План полуинтервала без учебного индекса.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
  AND order_purchase_timestamp < TIMESTAMP '2018-05-11';

-- Создаём один B-tree индекс для диапазона дат. Обе формы сравниваем
-- при одинаковом наборе индексов.
CREATE INDEX mosud_lab14_purchase_idx ON olist.orders (order_purchase_timestamp);
ANALYZE olist.orders;

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE DATE(order_purchase_timestamp) = DATE '2018-05-10';

-- Задание 5. Проверяем равенство результатов через EXCEPT в обе стороны.
WITH a AS (
    SELECT * FROM olist.orders
    WHERE DATE(order_purchase_timestamp) = DATE '2018-05-10'
), b AS (
    SELECT * FROM olist.orders
    WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
      AND order_purchase_timestamp < TIMESTAMP '2018-05-11'
)
SELECT (SELECT COUNT(*) FROM a) AS count_a,
       (SELECT COUNT(*) FROM b) AS count_b,
       (SELECT COUNT(*) FROM (SELECT * FROM a EXCEPT SELECT * FROM b) d) AS a_minus_b,
       (SELECT COUNT(*) FROM (SELECT * FROM b EXCEPT SELECT * FROM a) d) AS b_minus_a,
       NOT EXISTS (SELECT * FROM a EXCEPT SELECT * FROM b)
       AND NOT EXISTS (SELECT * FROM b EXCEPT SELECT * FROM a) AS equivalent;

-- Задание 6. Получаем оптимизированный план и сравниваем с исходным:
-- actual time, estimated/actual rows, buffers, строки, исключённые фильтром.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
  AND order_purchase_timestamp < TIMESTAMP '2018-05-11';

-- Задания 7–8. Эквивалентное преобразование предиката выборки позволяет
-- применить диапазон непосредственно при индексном доступе, не вычисляя DATE
-- для каждой строки. Фактическое улучшение оцениваем по полученным планам.
-- Удаляем учебный индекс после эксперимента.
DROP INDEX IF EXISTS olist.mosud_lab14_purchase_idx;
