-- Практическая работа №6
-- Подзапросы и логика предикатов
-- Денисова Анастасия Андреевна, ИНБО-21-23
-- Вариант 1
-- Продавцы, чья выручка выше средней выручки продавца

-- Задания 1-2. Основное решение через подзапросы

SELECT s.seller_id,
       (
           SELECT sum(oi.price)
           FROM olist.order_items oi
           WHERE oi.seller_id = s.seller_id
       ) AS revenue
FROM olist.sellers s
WHERE (
    SELECT sum(oi.price)
    FROM olist.order_items oi
    WHERE oi.seller_id = s.seller_id
) > (
    SELECT avg(t.revenue)
    FROM (
        SELECT seller_id, sum(price) AS revenue
        FROM olist.order_items
        GROUP BY seller_id
    ) t
)
ORDER BY revenue DESC, s.seller_id;


-- Задание 3. Альтернативное решение через CTE

WITH seller_revenue AS (
    SELECT seller_id,
           sum(price) AS revenue
    FROM olist.order_items
    GROUP BY seller_id
),
avg_revenue AS (
    SELECT avg(revenue) AS avg_value
    FROM seller_revenue
)
SELECT sr.seller_id,
       sr.revenue
FROM seller_revenue sr
CROSS JOIN avg_revenue ar
WHERE sr.revenue > ar.avg_value
ORDER BY sr.revenue DESC, sr.seller_id;


-- Задание 4. Проверка эквивалентности решений

WITH a AS (
    SELECT s.seller_id,
           (
               SELECT sum(oi.price)
               FROM olist.order_items oi
               WHERE oi.seller_id = s.seller_id
           ) AS revenue
    FROM olist.sellers s
    WHERE (
        SELECT sum(oi.price)
        FROM olist.order_items oi
        WHERE oi.seller_id = s.seller_id
    ) > (
        SELECT avg(t.revenue)
        FROM (
            SELECT seller_id, sum(price) AS revenue
            FROM olist.order_items
            GROUP BY seller_id
        ) t
    )
),
seller_revenue AS (
    SELECT seller_id, sum(price) AS revenue
    FROM olist.order_items
    GROUP BY seller_id
),
b AS (
    SELECT seller_id, revenue
    FROM seller_revenue
    WHERE revenue > (
        SELECT avg(revenue)
        FROM seller_revenue
    )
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



-- Задание 5. Использование ANY и ALL

WITH seller_revenue AS (
    SELECT seller_id, sum(price) AS revenue
    FROM olist.order_items
    GROUP BY seller_id
)
SELECT seller_id,
       revenue,
       revenue > ANY (
           SELECT revenue
           FROM seller_revenue
       ) AS greater_than_any,
       revenue >= ALL (
           SELECT revenue
           FROM seller_revenue
       ) AS greater_or_equal_all
FROM seller_revenue
ORDER BY revenue DESC, seller_id
LIMIT 10;


-- Вывод:
-- Задача поиска продавцов с выручкой выше средней
-- решена с помощью скалярных и коррелированных
-- подзапросов, а также с использованием CTE.
-- Оба способа вернули 628 продавцов.
-- Эквивалентность результатов подтверждена
-- оператором EXCEPT в обе стороны.
-- ANY проверяет выполнение условия хотя бы
-- для одного значения, ALL — для всех значений.


