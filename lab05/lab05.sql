-- Практическая работа №5
-- Кванторы, EXISTS и реляционное деление
-- Денисова Анастасия Андреевна, ИНБО-21-23
-- Вариант 1: SP, RJ, MG

-- Задание 1. Создание CTE target_states

WITH target_states(customer_state) AS (
    VALUES ('SP'), ('RJ'), ('MG')
)
SELECT *
FROM target_states;



-- Задание 2. Реляционное деление через NOT EXISTS

WITH target_states(customer_state) AS (
    VALUES ('SP'), ('RJ'), ('MG')
),
category_states AS (
    SELECT DISTINCT p.product_category_name,
           c.customer_state
    FROM olist.products p
    JOIN olist.order_items oi ON oi.product_id = p.product_id
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND p.product_category_name IS NOT NULL
),
categories AS (
    SELECT DISTINCT product_category_name
    FROM category_states
)
SELECT cat.product_category_name
FROM categories cat
WHERE NOT EXISTS (
    SELECT 1
    FROM target_states ts
    WHERE NOT EXISTS (
        SELECT 1
        FROM category_states cs
        WHERE cs.product_category_name = cat.product_category_name
          AND cs.customer_state = ts.customer_state
    )
)
ORDER BY cat.product_category_name;


-- Задание 3. Реляционное деление через GROUP BY и HAVING

WITH target_states(customer_state) AS (
    VALUES ('SP'), ('RJ'), ('MG')
),
category_states AS (
    SELECT DISTINCT p.product_category_name,
           c.customer_state
    FROM olist.products p
    JOIN olist.order_items oi ON oi.product_id = p.product_id
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND p.product_category_name IS NOT NULL
)
SELECT cs.product_category_name
FROM category_states cs
JOIN target_states ts
    ON cs.customer_state = ts.customer_state
GROUP BY cs.product_category_name
HAVING count(DISTINCT cs.customer_state) =
       (SELECT count(*) FROM target_states)
ORDER BY cs.product_category_name;


-- Задание 4. Реляционное деление через EXCEPT

WITH target_states(customer_state) AS (
    VALUES ('SP'), ('RJ'), ('MG')
),
category_states AS (
    SELECT DISTINCT p.product_category_name,
           c.customer_state
    FROM olist.products p
    JOIN olist.order_items oi ON oi.product_id = p.product_id
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND p.product_category_name IS NOT NULL
),
categories AS (
    SELECT DISTINCT product_category_name
    FROM category_states
)
SELECT cat.product_category_name
FROM categories cat
WHERE NOT EXISTS (
    SELECT customer_state
    FROM target_states
    EXCEPT
    SELECT cs.customer_state
    FROM category_states cs
    WHERE cs.product_category_name = cat.product_category_name
)
ORDER BY cat.product_category_name;



--
-- Задание 5. Проверка эквивалентности трех решений

WITH target_states(customer_state) AS (
    VALUES ('SP'), ('RJ'), ('MG')
),
category_states AS (
    SELECT DISTINCT p.product_category_name,
           c.customer_state
    FROM olist.products p
    JOIN olist.order_items oi ON oi.product_id = p.product_id
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND p.product_category_name IS NOT NULL
),
categories AS (
    SELECT DISTINCT product_category_name
    FROM category_states
),
a AS (
    SELECT cat.product_category_name
    FROM categories cat
    WHERE NOT EXISTS (
        SELECT 1
        FROM target_states ts
        WHERE NOT EXISTS (
            SELECT 1
            FROM category_states cs
            WHERE cs.product_category_name = cat.product_category_name
              AND cs.customer_state = ts.customer_state
        )
    )
),
b AS (
    SELECT cs.product_category_name
    FROM category_states cs
    JOIN target_states ts
        ON cs.customer_state = ts.customer_state
    GROUP BY cs.product_category_name
    HAVING count(DISTINCT cs.customer_state) =
           (SELECT count(*) FROM target_states)
),
c AS (
    SELECT cat.product_category_name
    FROM categories cat
    WHERE NOT EXISTS (
        SELECT customer_state
        FROM target_states
        EXCEPT
        SELECT cs.customer_state
        FROM category_states cs
        WHERE cs.product_category_name = cat.product_category_name
    )
)
SELECT
    (SELECT count(*) FROM a) AS count_a,
    (SELECT count(*) FROM b) AS count_b,
    (SELECT count(*) FROM c) AS count_c,
    NOT EXISTS (
        SELECT * FROM a
        EXCEPT
        SELECT * FROM b
    )
    AND NOT EXISTS (
        SELECT * FROM b
        EXCEPT
        SELECT * FROM a
    ) AS a_equals_b,
    NOT EXISTS (
        SELECT * FROM a
        EXCEPT
        SELECT * FROM c
    )
    AND NOT EXISTS (
        SELECT * FROM c
        EXCEPT
        SELECT * FROM a
    ) AS a_equals_c;



-- Задание 6. Диагностическая таблица

WITH target_states(customer_state) AS (
    VALUES ('SP'), ('RJ'), ('MG')
),
category_orders AS (
    SELECT p.product_category_name,
           c.customer_state,
           o.order_id
    FROM olist.products p
    JOIN olist.order_items oi ON oi.product_id = p.product_id
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND p.product_category_name IS NOT NULL
),
qualified_categories AS (
    SELECT co.product_category_name
    FROM category_orders co
    JOIN target_states ts
        ON co.customer_state = ts.customer_state
    GROUP BY co.product_category_name
    HAVING count(DISTINCT co.customer_state) =
           (SELECT count(*) FROM target_states)
)
SELECT co.product_category_name,
       co.customer_state,
       count(DISTINCT co.order_id) AS orders_count
FROM category_orders co
JOIN qualified_categories qc
    ON co.product_category_name = qc.product_category_name
JOIN target_states ts
    ON co.customer_state = ts.customer_state
GROUP BY co.product_category_name, co.customer_state
ORDER BY co.product_category_name, co.customer_state;



-- Задание 7. Проверка пустого target_states

WITH target_states(customer_state) AS (
    SELECT 'SP'::text
    WHERE false
),
category_states AS (
    SELECT DISTINCT p.product_category_name,
           c.customer_state
    FROM olist.products p
    JOIN olist.order_items oi ON oi.product_id = p.product_id
    JOIN olist.orders o ON o.order_id = oi.order_id
    JOIN olist.customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND p.product_category_name IS NOT NULL
),
categories AS (
    SELECT DISTINCT product_category_name
    FROM category_states
),
a AS (
    SELECT cat.product_category_name
    FROM categories cat
    WHERE NOT EXISTS (
        SELECT 1
        FROM target_states ts
        WHERE NOT EXISTS (
            SELECT 1
            FROM category_states cs
            WHERE cs.product_category_name = cat.product_category_name
              AND cs.customer_state = ts.customer_state
        )
    )
),
b AS (
    SELECT cs.product_category_name
    FROM category_states cs
    JOIN target_states ts
        ON cs.customer_state = ts.customer_state
    GROUP BY cs.product_category_name
    HAVING count(DISTINCT cs.customer_state) =
           (SELECT count(*) FROM target_states)
),
c AS (
    SELECT cat.product_category_name
    FROM categories cat
    WHERE NOT EXISTS (
        SELECT customer_state
        FROM target_states
        EXCEPT
        SELECT cs.customer_state
        FROM category_states cs
        WHERE cs.product_category_name = cat.product_category_name
    )
)
SELECT
    (SELECT count(*) FROM target_states) AS states_count,
    (SELECT count(*) FROM categories) AS total_categories,
    (SELECT count(*) FROM a) AS count_a,
    (SELECT count(*) FROM b) AS count_b,
    (SELECT count(*) FROM c) AS count_c;


-- Вывод:
-- Реляционное деление реализовано тремя способами:
-- двойной NOT EXISTS, GROUP BY/HAVING и EXCEPT.
-- Для штатов SP, RJ и MG получено 68 категорий.
-- Эквивалентность результатов подтверждена.
-- При пустом множестве target_states двойной
-- NOT EXISTS и EXCEPT возвращают все 73 категории
-- доставленных заказов.
-- GROUP BY/HAVING с INNER JOIN возвращает 0 строк,
-- поскольку при соединении с пустым множеством
-- группы не образуются.
-- Это демонстрирует принцип вакуумной истинности.

