-- Практическая работа №3
-- Выборка, проекция, переименование и реляционная алгебра
-- Денисова Анастасия Андреевна, ИНБО-21-23
-- Вариант 1

-- Задание 1. Исходное отношение
-- Отношение: olist.orders
-- Атрибуты: order_id, customer_id,
-- order_purchase_timestamp, order_status

-- Задание 2. Реляционная алгебра
-- π(order_id, customer_id, order_purchase_timestamp)
-- (σ(order_status = 'delivered' AND
-- order_purchase_timestamp >= '2018-01-01' AND
-- order_purchase_timestamp < '2018-04-01')(orders))

-- Задание 3. Реализация в SQL

SELECT order_id, customer_id, order_purchase_timestamp
FROM olist.orders
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2018-01-01'
  AND order_purchase_timestamp < '2018-04-01';


-- Задание 4. Эквивалентность последовательных выборок

WITH a AS (
    SELECT order_id, customer_id, order_purchase_timestamp
    FROM olist.orders
    WHERE order_status = 'delivered'
      AND order_purchase_timestamp >= '2018-01-01'
      AND order_purchase_timestamp < '2018-04-01'
),
b AS (
    SELECT order_id, customer_id, order_purchase_timestamp
    FROM (
        SELECT *
        FROM olist.orders
        WHERE order_status = 'delivered'
    ) t
    WHERE order_purchase_timestamp >= '2018-01-01'
      AND order_purchase_timestamp < '2018-04-01'
)
SELECT
    (SELECT count(*) FROM a) AS count_a,
    (SELECT count(*) FROM b) AS count_b,
    NOT EXISTS (
        SELECT * FROM a
        EXCEPT
        SELECT * FROM b
    )
    AND NOT EXISTS (
        SELECT * FROM b
        EXCEPT
        SELECT * FROM a
    ) AS equivalent;


-- Задание 5. Раннее исключение ненужных столбцов

WITH a AS (
    SELECT order_id, customer_id, order_purchase_timestamp
    FROM olist.orders
    WHERE order_status = 'delivered'
      AND order_purchase_timestamp >= '2018-01-01'
      AND order_purchase_timestamp < '2018-04-01'
),
b AS (
    SELECT order_id, customer_id, order_purchase_timestamp
    FROM (
        SELECT order_id, customer_id,
               order_purchase_timestamp, order_status
        FROM olist.orders
    ) t
    WHERE order_status = 'delivered'
      AND order_purchase_timestamp >= '2018-01-01'
      AND order_purchase_timestamp < '2018-04-01'
)
SELECT
    (SELECT count(*) FROM a) AS count_a,
    (SELECT count(*) FROM b) AS count_b,
    NOT EXISTS (
        SELECT * FROM a
        EXCEPT
        SELECT * FROM b
    )
    AND NOT EXISTS (
        SELECT * FROM b
        EXCEPT
        SELECT * FROM a
    ) AS equivalent;


-- Задание 6. Проверка дубликатов при проекции

WITH a AS (
    SELECT order_id, customer_id, order_purchase_timestamp
    FROM olist.orders
    WHERE order_status = 'delivered'
      AND order_purchase_timestamp >= '2018-01-01'
      AND order_purchase_timestamp < '2018-04-01'
)
SELECT
    count(*) AS total_rows,
    count(DISTINCT (order_id, customer_id,
                    order_purchase_timestamp)) AS unique_rows,
    count(*) - count(DISTINCT (order_id, customer_id,
                              order_purchase_timestamp)) AS duplicates
FROM a;


-- Вывод:
-- Последовательное применение условий выборки
-- эквивалентно их одновременному применению.
-- Раннее исключение ненужных атрибутов
-- не изменяет результат запроса.
-- Дубликаты при проекции отсутствуют,
-- поскольку order_id является первичным ключом.