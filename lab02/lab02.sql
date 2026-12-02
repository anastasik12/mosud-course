-- Практическая работа №2
-- Множества и мультимножества в SQL
-- Денисова Анастасия Андреевна, ИНБО-21-23
-- Вариант 1: X = SP, Y = RJ


-- Задание 1. Запрос A

SELECT oi.product_id
FROM olist.order_items oi
JOIN olist.orders o ON o.order_id = oi.order_id
JOIN olist.customers c ON c.customer_id = o.customer_id
WHERE c.customer_state = 'SP'
  AND o.order_status = 'delivered';

-- Запрос B

SELECT oi.product_id
FROM olist.order_items oi
JOIN olist.orders o ON o.order_id = oi.order_id
JOIN olist.customers c ON c.customer_id = o.customer_id
WHERE c.customer_state = 'RJ'
  AND o.order_status = 'delivered';

-- Количество строк и уникальных товаров

SELECT c.customer_state,
       count(*) AS total_rows,
       count(DISTINCT oi.product_id) AS unique_products
FROM olist.order_items oi
JOIN olist.orders o ON o.order_id = oi.order_id
JOIN olist.customers c ON c.customer_id = o.customer_id
WHERE c.customer_state IN ('SP', 'RJ')
  AND o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY c.customer_state;


-- Задание 2. UNION и UNION ALL

WITH a AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'SP'
      AND o.order_status = 'delivered'
),
b AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'RJ'
      AND o.order_status = 'delivered'
)
SELECT 'UNION' AS operation, count(*) AS rows_count
FROM (
    SELECT product_id FROM a
    UNION
    SELECT product_id FROM b
) t
UNION ALL
SELECT 'UNION ALL', count(*)
FROM (
    SELECT product_id FROM a
    UNION ALL
    SELECT product_id FROM b
) t;


-- Задание 3. INTERSECT

WITH a AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'SP'
      AND o.order_status = 'delivered'
),
b AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'RJ'
      AND o.order_status = 'delivered'
)
SELECT count(*) AS intersection_count
FROM (
    SELECT product_id FROM a
    INTERSECT
    SELECT product_id FROM b
) t;


-- Задание 4. EXCEPT

WITH a AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'SP'
      AND o.order_status = 'delivered'
),
b AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'RJ'
      AND o.order_status = 'delivered'
)
SELECT 'A - B' AS operation, count(*) AS rows_count
FROM (
    SELECT product_id FROM a
    EXCEPT
    SELECT product_id FROM b
) t
UNION ALL
SELECT 'B - A', count(*)
FROM (
    SELECT product_id FROM b
    EXCEPT
    SELECT product_id FROM a
) t;



-- Задание 5. Коммутативность объединения и пересечения

WITH a AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'SP'
      AND o.order_status = 'delivered'
),
b AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'RJ'
      AND o.order_status = 'delivered'
)
SELECT
    ARRAY(SELECT product_id FROM a
          UNION
          SELECT product_id FROM b
          ORDER BY product_id)
    =
    ARRAY(SELECT product_id FROM b
          UNION
          SELECT product_id FROM a
          ORDER BY product_id)
    AS union_commutative,

    ARRAY(SELECT product_id FROM a
          INTERSECT
          SELECT product_id FROM b
          ORDER BY product_id)
    =
    ARRAY(SELECT product_id FROM b
          INTERSECT
          SELECT product_id FROM a
          ORDER BY product_id)
    AS intersect_commutative;
    
    
    
    -- Задание 6. Некоммутативность разности

WITH a AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'SP'
      AND o.order_status = 'delivered'
),
b AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'RJ'
      AND o.order_status = 'delivered'
)
SELECT
    ARRAY(SELECT product_id FROM a
          EXCEPT
          SELECT product_id FROM b
          ORDER BY product_id)
    =
    ARRAY(SELECT product_id FROM b
          EXCEPT
          SELECT product_id FROM a
          ORDER BY product_id)
    AS except_commutative;


-- Задание 7. Пересечение через EXISTS

WITH a AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'SP'
      AND o.order_status = 'delivered'
),
b AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'RJ'
      AND o.order_status = 'delivered'
)
SELECT count(DISTINCT a.product_id) AS exists_count
FROM a
WHERE EXISTS (
    SELECT 1
    FROM b
    WHERE b.product_id = a.product_id
);


-- Задание 8. Демонстрация дубликатов

WITH a AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'SP'
      AND o.order_status = 'delivered'
),
b AS (
    SELECT oi.product_id
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE c.customer_state = 'RJ'
      AND o.order_status = 'delivered'
),
ab AS (
    SELECT product_id FROM a
    UNION ALL
    SELECT product_id FROM b
)
SELECT product_id, count(*) AS occurrences
FROM ab
GROUP BY product_id
HAVING count(*) > 1
ORDER BY occurrences DESC, product_id
LIMIT 10;

-- Вывод:
-- SQL по умолчанию работает с мультимножествами,
-- поскольку результаты запросов могут содержать дубликаты.
-- UNION, INTERSECT и EXCEPT исключают дубликаты,
-- а UNION ALL сохраняет все записи.
-- Объединение и пересечение коммутативны,
-- разность множеств некоммутативна.
-- Пересечение через EXISTS с DISTINCT дает
-- такой же результат, как INTERSECT.


