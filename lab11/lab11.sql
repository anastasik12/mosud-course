
-- ПР11

-- Практическая работа №11
-- Представления, CTE и рекурсивные запросы
-- Денисова Анастасия Андреевна, ИНБО-21-23
-- Вариант 1. SP

-- Задание 1. Создание представления

CREATE OR REPLACE VIEW lab.v_order_summary AS
SELECT o.order_id,
       c.customer_state,
       count(oi.order_item_id) AS items_count,
       COALESCE(sum(oi.price + oi.freight_value), 0)
           AS total_amount
FROM olist.orders o
JOIN olist.customers c
    ON o.customer_id = c.customer_id
LEFT JOIN olist.order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.order_id, c.customer_state;

-- Просмотр представления

SELECT *
FROM lab.v_order_summary
ORDER BY order_id
LIMIT 10;

-- Проверка количества строк

SELECT count(*) AS total_rows,
       count(DISTINCT order_id) AS unique_orders
FROM lab.v_order_summary;



-- Задание 2. Материализованное представление

CREATE MATERIALIZED VIEW lab.mv_monthly_state_sales AS
SELECT date_trunc('month', o.order_purchase_timestamp)::date
           AS sales_month,
       v.customer_state,
       count(*) AS orders_count,
       sum(v.items_count) AS items_count,
       sum(v.total_amount) AS total_sales
FROM lab.v_order_summary v
JOIN olist.orders o
    ON v.order_id = o.order_id
GROUP BY date_trunc('month', o.order_purchase_timestamp)::date,
         v.customer_state;

-- Просмотр материализованного представления

SELECT *
FROM lab.mv_monthly_state_sales
ORDER BY sales_month, customer_state;

-- Обновление материализованного представления

REFRESH MATERIALIZED VIEW lab.mv_monthly_state_sales;

-- Проверка количества строк

SELECT count(*) AS total_rows
FROM lab.mv_monthly_state_sales;



--

-- Задание 3. Аналитический запрос с использованием CTE

WITH monthly_sales AS (
    SELECT sales_month,
           customer_state,
           orders_count,
           total_sales
    FROM lab.mv_monthly_state_sales
),
total_monthly AS (
    SELECT sales_month,
           sum(total_sales) AS country_sales
    FROM monthly_sales
    GROUP BY sales_month
),
state_sales AS (
    SELECT sales_month,
           customer_state,
           orders_count,
           total_sales
    FROM monthly_sales
    WHERE customer_state = 'SP'
)
SELECT s.sales_month,
       s.customer_state,
       s.orders_count,
       s.total_sales,
       t.country_sales,
       round(
           100.0 * s.total_sales /
           NULLIF(t.country_sales, 0), 2
       ) AS sales_share_percent
FROM state_sales s
JOIN total_monthly t
    ON s.sales_month = t.sales_month
ORDER BY s.sales_month;




-- Задание 4. Создание географической иерархии

CREATE TABLE lab.geo_tree (
    node_id text PRIMARY KEY,
    parent_id text,
    node_name text NOT NULL,
    node_type text NOT NULL,

    CONSTRAINT fk_geo_tree_parent
        FOREIGN KEY (parent_id)
        REFERENCES lab.geo_tree(node_id),

    CONSTRAINT ck_geo_tree_type
        CHECK (node_type IN ('country', 'state', 'city'))
);



-- Добавление страны

INSERT INTO lab.geo_tree
    (node_id, parent_id, node_name, node_type)
VALUES ('BR', NULL, 'Brazil', 'country');

-- Добавление штатов

INSERT INTO lab.geo_tree
    (node_id, parent_id, node_name, node_type)
SELECT DISTINCT customer_state,
       'BR',
       customer_state,
       'state'
FROM olist.customers
WHERE customer_state IS NOT NULL;

-- Добавление городов

INSERT INTO lab.geo_tree
    (node_id, parent_id, node_name, node_type)
SELECT DISTINCT customer_state || ':' || customer_city,
       customer_state,
       customer_city,
       'city'
FROM olist.customers
WHERE customer_state IS NOT NULL
  AND customer_city IS NOT NULL;




-- Проверка количества узлов каждого типа

SELECT node_type,
       count(*) AS nodes_count
FROM lab.geo_tree
GROUP BY node_type
ORDER BY node_type;



-- Задание 5. Рекурсивный запрос для штата SP

WITH RECURSIVE subtree AS (
    SELECT node_id,
           parent_id,
           node_name,
           node_type,
           0 AS depth,
           node_name::text AS path
    FROM lab.geo_tree
    WHERE node_id = 'SP'

    UNION ALL

    SELECT g.node_id,
           g.parent_id,
           g.node_name,
           g.node_type,
           s.depth + 1,
           s.path || ' -> ' || g.node_name
    FROM lab.geo_tree g
    JOIN subtree s
        ON g.parent_id = s.node_id
)
SELECT *
FROM subtree
ORDER BY depth, node_name;






-- Задание 6. Обратный рекурсивный запрос

WITH RECURSIVE ancestors AS (
    SELECT node_id,
           parent_id,
           node_name,
           node_type,
           0 AS depth,
           node_name::text AS path
    FROM lab.geo_tree
    WHERE node_id = 'SP:sao paulo'

    UNION ALL

    SELECT g.node_id,
           g.parent_id,
           g.node_name,
           g.node_type,
           a.depth + 1,
           a.path || ' -> ' || g.node_name
    FROM lab.geo_tree g
    JOIN ancestors a
        ON g.node_id = a.parent_id
)
SELECT *
FROM ancestors
ORDER BY depth;







-- Задание 7. Подсчет потомков каждого штата

WITH RECURSIVE descendants AS (
    SELECT node_id AS state_id,
           node_id,
           parent_id,
           0 AS depth
    FROM lab.geo_tree
    WHERE node_type = 'state'

    UNION ALL

    SELECT d.state_id,
           g.node_id,
           g.parent_id,
           d.depth + 1
    FROM lab.geo_tree g
    JOIN descendants d
        ON g.parent_id = d.node_id
)
SELECT state_id AS customer_state,
       count(*) FILTER (WHERE depth > 0)
           AS descendants_count
FROM descendants
GROUP BY state_id
ORDER BY descendants_count DESC, state_id;





-- Вывод:
-- Создано обычное представление v_order_summary
-- и материализованное представление mv_monthly_state_sales.
-- Выполнен аналитический запрос с тремя CTE.
-- Построена географическая иерархия страна - штат - город.
-- Иерархия содержит 4338 узлов.
-- С помощью WITH RECURSIVE выполнен прямой
-- и обратный обход иерархии.
-- Для штата SP обнаружено 629 дочерних узлов.
-- Определено количество потомков каждого штата.

