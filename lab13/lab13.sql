-- Практическая работа №13. Индексы и физический доступ к данным
-- Денисова Анастасия Андреевна, ИНБО-21-23. Вариант 1.

-- Задание 1. Проверяем существующие индексы. Удаляем только индексы этой работы.
-- Первичные ключи не затрагиваем. Другие самостоятельно созданные индексы
-- на orders при наличии следует проверить до начала эксперимента.
DROP INDEX IF EXISTS olist.mosud_lab13_purchase_idx;
DROP INDEX IF EXISTS olist.mosud_lab13_purchase_status_idx;
SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'olist' AND tablename = 'orders';

-- Задание 2. Выбираем заказы за один день и проверяем селективность.
ANALYZE olist.orders;
SELECT COUNT(*) AS total_orders,
       COUNT(*) FILTER (WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
                         AND order_purchase_timestamp < TIMESTAMP '2018-05-11') AS selected_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
                         AND order_purchase_timestamp < TIMESTAMP '2018-05-11') / NULLIF(COUNT(*), 0), 2) AS selected_percent
FROM olist.orders;

-- Задание 3. Снимаем исходные планы для диапазона и диапазона со статусом.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
  AND order_purchase_timestamp < TIMESTAMP '2018-05-11';

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
  AND order_purchase_timestamp < TIMESTAMP '2018-05-11'
  AND order_status = 'delivered';

-- Задания 4–5. Создаём B-tree индекс по дате покупки для поиска по диапазону.
CREATE INDEX mosud_lab13_purchase_idx ON olist.orders (order_purchase_timestamp);
ANALYZE olist.orders;

-- Задание 6. Повторяем запросы для сравнения времени, строк, scan и buffers.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
  AND order_purchase_timestamp < TIMESTAMP '2018-05-11';

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
  AND order_purchase_timestamp < TIMESTAMP '2018-05-11'
  AND order_status = 'delivered';

-- Задание 7. Расширяем диапазон: при выборе большей части таблицы Seq Scan
-- может оказаться дешевле индексного доступа.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2016-01-01'
  AND order_purchase_timestamp < TIMESTAMP '2019-01-01';

-- Задание 8. Определяем размер простого индекса.
SELECT PG_RELATION_SIZE('olist.mosud_lab13_purchase_idx') AS index_bytes,
       PG_SIZE_PRETTY(PG_RELATION_SIZE('olist.mosud_lab13_purchase_idx')) AS index_size;

-- Задание 9. Сравниваем с составным индексом с INCLUDE. Дата стоит первой
-- для поиска по диапазону, статус — вторым ключом, order_id — дополнительным полем.
-- Удаляем простой индекс, чтобы исключить конкуренцию учебных индексов.
DROP INDEX IF EXISTS olist.mosud_lab13_purchase_idx;
CREATE INDEX mosud_lab13_purchase_status_idx ON olist.orders
    (order_purchase_timestamp, order_status) INCLUDE (order_id);
ANALYZE olist.orders;

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
  AND order_purchase_timestamp < TIMESTAMP '2018-05-11'
  AND order_status = 'delivered';

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
  AND order_purchase_timestamp < TIMESTAMP '2018-05-11';

SELECT PG_RELATION_SIZE('olist.mosud_lab13_purchase_status_idx') AS index_bytes,
       PG_SIZE_PRETTY(PG_RELATION_SIZE('olist.mosud_lab13_purchase_status_idx')) AS index_size;

-- Дополнительная проверка INCLUDE: запрос только к столбцам индекса.
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_purchase_timestamp, order_status, order_id FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-05-10'
  AND order_purchase_timestamp < TIMESTAMP '2018-05-11'
  AND order_status = 'delivered';

-- Задание 10. Удаляем тестовые индексы. Команды создания для воспроизведения:
-- CREATE INDEX mosud_lab13_purchase_idx ON olist.orders (order_purchase_timestamp);
-- CREATE INDEX mosud_lab13_purchase_status_idx ON olist.orders
--     (order_purchase_timestamp, order_status) INCLUDE (order_id);
DROP INDEX IF EXISTS olist.mosud_lab13_purchase_idx;
DROP INDEX IF EXISTS olist.mosud_lab13_purchase_status_idx;
