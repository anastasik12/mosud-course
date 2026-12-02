
-- ПР7

-- Практическая работа №7
-- NULL, трехзначная логика и качество данных
-- Денисова Анастасия Андреевна, ИНБО-21-23

-- Задание 1. Подсчет NULL

-- Таблица orders

SELECT count(*) AS total_rows,
       count(*) FILTER (WHERE order_status IS NULL)
           AS null_order_status,
       count(*) FILTER (WHERE order_purchase_timestamp IS NULL)
           AS null_purchase_timestamp,
       count(*) FILTER (WHERE order_approved_at IS NULL)
           AS null_approved_at,
       count(*) FILTER (WHERE order_delivered_carrier_date IS NULL)
           AS null_carrier_date,
       count(*) FILTER (WHERE order_delivered_customer_date IS NULL)
           AS null_customer_date,
       count(*) FILTER (WHERE order_estimated_delivery_date IS NULL)
           AS null_estimated_date
FROM olist.orders;

-- Таблица products

SELECT count(*) AS total_rows,
       count(*) FILTER (WHERE product_category_name IS NULL)
           AS null_category,
       count(*) FILTER (WHERE product_name_lenght IS NULL)
           AS null_name_lenght,
       count(*) FILTER (WHERE product_description_lenght IS NULL)
           AS null_description_lenght,
       count(*) FILTER (WHERE product_photos_qty IS NULL)
           AS null_photos_qty,
       count(*) FILTER (WHERE product_weight_g IS NULL)
           AS null_weight,
       count(*) FILTER (WHERE product_length_cm IS NULL)
           AS null_length,
       count(*) FILTER (WHERE product_height_cm IS NULL)
           AS null_height,
       count(*) FILTER (WHERE product_width_cm IS NULL)
           AS null_width
FROM olist.products;

-- Таблица order_reviews

SELECT count(*) AS total_rows,
       count(*) FILTER (WHERE review_score IS NULL)
           AS null_score,
       count(*) FILTER (WHERE review_comment_title IS NULL)
           AS null_title,
       count(*) FILTER (WHERE review_comment_message IS NULL)
           AS null_message,
       count(*) FILTER (WHERE review_creation_date IS NULL)
           AS null_creation_date,
       count(*) FILTER (WHERE review_answer_timestamp IS NULL)
           AS null_answer_timestamp
FROM olist.order_reviews;


-- Задание 2. Сравнение COUNT(*) и COUNT(столбец)

SELECT count(*) AS total_orders,
       count(order_delivered_customer_date) AS orders_with_delivery_date,
       count(*) - count(order_delivered_customer_date) AS null_delivery_date
FROM olist.orders;


-- Задание 3. Сравнение с NULL

-- Некорректная проверка NULL

SELECT count(*) AS incorrect_null
FROM olist.orders
WHERE order_delivered_customer_date = NULL;

SELECT count(*) AS incorrect_not_null
FROM olist.orders
WHERE order_delivered_customer_date <> NULL;

-- Корректная проверка NULL

SELECT count(*) AS correct_null
FROM olist.orders
WHERE order_delivered_customer_date IS NULL;

SELECT count(*) AS correct_not_null
FROM olist.orders
WHERE order_delivered_customer_date IS NOT NULL;



-- Задание 4. IS DISTINCT FROM

SELECT
    1 = NULL AS ordinary_comparison,
    1 IS DISTINCT FROM NULL AS different_from_null,
    NULL IS DISTINCT FROM NULL AS null_comparison,
    NULL IS NOT DISTINCT FROM NULL AS null_equality;

SELECT count(*) AS distinct_from_null
FROM olist.orders
WHERE order_delivered_customer_date IS DISTINCT FROM NULL;

SELECT count(*) AS not_distinct_from_null
FROM olist.orders
WHERE order_delivered_customer_date IS NOT DISTINCT FROM NULL;



-- Задание 5. Сравнение NOT IN и NOT EXISTS

DROP TABLE IF EXISTS pg_temp.temp_ids;

CREATE TEMP TABLE temp_ids (
    order_id text
);

INSERT INTO temp_ids (order_id)
SELECT order_id
FROM olist.orders
ORDER BY order_id
LIMIT 1;

INSERT INTO temp_ids (order_id)
VALUES (NULL);

SELECT *
FROM temp_ids;

-- Использование NOT IN

SELECT count(*) AS not_in_count
FROM olist.orders o
WHERE o.order_id NOT IN (
    SELECT order_id
    FROM temp_ids
);

-- Использование NOT EXISTS

SELECT count(*) AS not_exists_count
FROM olist.orders o
WHERE NOT EXISTS (
    SELECT 1
    FROM temp_ids t
    WHERE t.order_id = o.order_id
);

-- Исправленный вариант NOT IN

SELECT count(*) AS corrected_not_in_count
FROM olist.orders o
WHERE o.order_id NOT IN (
    SELECT order_id
    FROM temp_ids
    WHERE order_id IS NOT NULL
);


-- Задание 6. Фильтрация LEFT JOIN в ON и WHERE

-- Фильтрация в ON

SELECT count(DISTINCT o.order_id) AS orders_count,
       count(r.review_id) AS reviews_count
FROM olist.orders o
LEFT JOIN olist.order_reviews r
    ON o.order_id = r.order_id
    AND r.review_score = 5;

-- Фильтрация в WHERE

SELECT count(DISTINCT o.order_id) AS orders_count,
       count(r.review_id) AS reviews_count
FROM olist.orders o
LEFT JOIN olist.order_reviews r
    ON o.order_id = r.order_id
WHERE r.review_score = 5;


-- Задание 7. Использование COALESCE и NULLIF

-- Замена NULL на текстовое значение

SELECT review_id,
       review_comment_title,
       COALESCE(review_comment_title, 'Без заголовка')
           AS corrected_title,
       COALESCE(review_comment_message, 'Без комментария')
           AS corrected_message
FROM olist.order_reviews
WHERE review_comment_title IS NULL
   OR review_comment_message IS NULL
LIMIT 10;

-- Использование NULLIF

SELECT NULLIF(0, 0) AS result_1,
       NULLIF(10, 0) AS result_2,
       100.0 / NULLIF(0, 0) AS safe_division;

-- Расчет доли заказов без даты доставки

SELECT count(*) AS total_orders,
       count(*) FILTER (
           WHERE order_delivered_customer_date IS NULL
       ) AS missing_delivery_date,
       round(
           100.0 * count(*) FILTER (
               WHERE order_delivered_customer_date IS NULL
           ) / NULLIF(count(*), 0), 2
       ) AS missing_percent
FROM olist.orders;



-- Задание 8. Мини-профиль качества данных

WITH quality AS (
    SELECT 'orders' AS table_name,
           'order_approved_at' AS column_name,
           count(*) AS total_rows,
           count(*) - count(order_approved_at) AS null_count
    FROM olist.orders

    UNION ALL

    SELECT 'orders',
           'order_delivered_carrier_date',
           count(*),
           count(*) - count(order_delivered_carrier_date)
    FROM olist.orders

    UNION ALL

    SELECT 'orders',
           'order_delivered_customer_date',
           count(*),
           count(*) - count(order_delivered_customer_date)
    FROM olist.orders

    UNION ALL

    SELECT 'products',
           'product_category_name',
           count(*),
           count(*) - count(product_category_name)
    FROM olist.products

    UNION ALL

    SELECT 'products',
           'product_weight_g',
           count(*),
           count(*) - count(product_weight_g)
    FROM olist.products

    UNION ALL

    SELECT 'order_reviews',
           'review_comment_title',
           count(*),
           count(*) - count(review_comment_title)
    FROM olist.order_reviews

    UNION ALL

    SELECT 'order_reviews',
           'review_comment_message',
           count(*),
           count(*) - count(review_comment_message)
    FROM olist.order_reviews
)
SELECT table_name,
       column_name,
       total_rows,
       null_count,
       round(
           100.0 * null_count / NULLIF(total_rows, 0), 2
       ) AS null_percent
FROM quality
ORDER BY null_percent DESC, table_name, column_name;



-- Задание 9. Обоснование пропусков

-- Естественные пропуски:
-- review_comment_title и review_comment_message:
-- покупатель может поставить оценку без текста отзыва.
-- Отсутствие заголовка или комментария допустимо.

-- order_approved_at, order_delivered_carrier_date,
-- order_delivered_customer_date:
-- пропуски могут быть связаны с отменой заказа
-- или незавершенным процессом доставки.
-- Для доставленных заказов отсутствие даты доставки
-- является потенциальной проблемой качества данных.

-- Проблемные пропуски:
-- product_category_name: отсутствие категории
-- затрудняет классификацию товаров и их анализ.

-- product_weight_g: отсутствие веса товара
-- затрудняет расчет стоимости доставки.

-- Вывод:
-- В ходе работы изучена трехзначная логика SQL,
-- особенности обработки NULL, операторы
-- IS NULL, IS DISTINCT FROM, NOT IN и NOT EXISTS.
-- Рассмотрено влияние фильтрации на LEFT JOIN.
-- Использованы функции COALESCE и NULLIF.
-- Сформирован профиль качества данных.
-- Не все пропуски являются ошибками:
-- необходимо учитывать их бизнес-контекст.