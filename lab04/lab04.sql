-- Практическая работа №4
-- Соединения отношений и сложные JOIN
-- Денисова Анастасия Андреевна, ИНБО-21-23
-- Вариант 1. Доставка по штатам

-- Задание 1. Основной запрос

WITH items AS (
    SELECT order_id, count(*) AS items_count
    FROM olist.order_items
    GROUP BY order_id
)
SELECT c.customer_state,
       count(*) AS orders_count,
       sum(i.items_count) AS items_count,
       round(avg(
           extract(epoch FROM (
               o.order_delivered_customer_date -
               o.order_estimated_delivery_date
           )) / 86400
       ), 2) AS avg_delay_days,
       count(*) FILTER (
           WHERE o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
       ) AS late_orders
FROM olist.customers c
JOIN olist.orders o ON o.customer_id = c.customer_id
JOIN items i ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY c.customer_state;


-- Задание 2. Кратность связей

-- customers -> orders: 1:N по customer_id.
-- Каждый заказ связан с одним покупателем.

-- orders -> order_items: 1:N по order_id.
-- Один заказ может содержать несколько товарных позиций.

-- orders -> items: 1:0..1 по order_id.
-- После предварительной агрегации каждому заказу
-- соответствует не более одной строки из items.
-- Это предотвращает размножение строк заказов.


-- Задание 3. LEFT JOIN

SELECT o.order_id,
       o.order_status,
       count(oi.order_item_id) AS items_count
FROM olist.orders o
LEFT JOIN olist.order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_status
ORDER BY items_count, o.order_id;


-- Задание 4. Антисоединение

SELECT o.order_id,
       o.order_status
FROM olist.orders o
LEFT JOIN olist.order_items oi
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;

-- Количество заказов без товарных позиций

SELECT count(*) AS orders_without_items
FROM olist.orders o
LEFT JOIN olist.order_items oi
    ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;


-- Задание 5. Ошибочный JOIN

SELECT count(*) AS joined_rows,
       count(DISTINCT o.order_id) AS unique_orders,
       count(*) - count(DISTINCT o.order_id) AS extra_rows
FROM olist.customers c
JOIN olist.orders o ON o.customer_id = c.customer_id
JOIN olist.order_items oi ON oi.order_id = o.order_id;

-- Задание 6. Исправление размножения строк

WITH items AS (
    SELECT order_id, count(*) AS items_count
    FROM olist.order_items
    GROUP BY order_id
)
SELECT count(*) AS joined_rows,
       count(DISTINCT o.order_id) AS unique_orders,
       count(*) - count(DISTINCT o.order_id) AS extra_rows
FROM olist.customers c
JOIN olist.orders o ON o.customer_id = c.customer_id
JOIN items i ON i.order_id = o.order_id;

-- Задание 7. Реляционная алгебра

-- C = customers
-- O = orders
-- I = order_items

-- I_agg = γ(order_id; COUNT(*) → items_count)(I)

-- R = C ⋈(C.customer_id = O.customer_id) O
--       ⋈(O.order_id = I_agg.order_id) I_agg

-- S = σ(order_status = 'delivered' AND
--       order_delivered_customer_date IS NOT NULL AND
--       order_estimated_delivery_date IS NOT NULL)(R)

-- Результат:
-- γ(customer_state;
--   COUNT(*) → orders_count,
--   SUM(items_count) → items_count,
--   AVG(delay_days) → avg_delay_days,
--   SUM(late_flag) → late_orders)(S)

-- delay_days — разность фактической и плановой
-- дат доставки, выраженная в днях.
-- late_flag = 1 при опоздании, иначе 0.


-- Вывод:
-- В работе рассмотрены INNER JOIN, LEFT JOIN
-- и антисоединение.
-- LEFT JOIN позволяет сохранить заказы без
-- товарных позиций. Таких заказов обнаружено 775.
-- При соединении отношений с кратностью 1:N
-- возникло размножение строк на 13984 записи.
-- Предварительная агрегация устранила эту проблему.
-- Получено 98666 уникальных заказов без размножения.
