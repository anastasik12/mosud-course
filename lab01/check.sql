
-- Количество строк в таблицах
SELECT 'customers' AS table_name, count(*) AS rows_count FROM olist.customers
UNION ALL SELECT 'geolocation', count(*) FROM olist.geolocation
UNION ALL SELECT 'orders', count(*) FROM olist.orders
UNION ALL SELECT 'order_items', count(*) FROM olist.order_items
UNION ALL SELECT 'order_payments', count(*) FROM olist.order_payments
UNION ALL SELECT 'order_reviews', count(*) FROM olist.order_reviews
UNION ALL SELECT 'products', count(*) FROM olist.products
UNION ALL SELECT 'sellers', count(*) FROM olist.sellers
UNION ALL SELECT 'product_category_name_translation', count(*) FROM olist.product_category_name_translation;

-- Проверка NULL в ключевых полях
SELECT 'customers' AS table_name, count(*) AS null_keys
FROM olist.customers
WHERE customer_id IS NULL
UNION ALL SELECT 'orders', count(*) FROM olist.orders
WHERE order_id IS NULL OR customer_id IS NULL
UNION ALL SELECT 'order_items', count(*) FROM olist.order_items
WHERE order_id IS NULL OR order_item_id IS NULL
   OR product_id IS NULL OR seller_id IS NULL
UNION ALL SELECT 'order_payments', count(*) FROM olist.order_payments
WHERE order_id IS NULL OR payment_sequential IS NULL
UNION ALL SELECT 'order_reviews', count(*) FROM olist.order_reviews
WHERE review_id IS NULL OR order_id IS NULL
UNION ALL SELECT 'products', count(*) FROM olist.products
WHERE product_id IS NULL
UNION ALL SELECT 'sellers', count(*) FROM olist.sellers
WHERE seller_id IS NULL
UNION ALL SELECT 'product_category_name_translation', count(*)
FROM olist.product_category_name_translation
WHERE product_category_name IS NULL;

-- Проверка ссылочной целостности
SELECT count(*) AS orphan_items
FROM olist.order_items oi
LEFT JOIN olist.orders o ON o.order_id = oi.order_id
WHERE o.order_id IS NULL;
