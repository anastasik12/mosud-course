
-- ПР9

-- Практическая работа №9
-- Функциональные зависимости и нормализация
-- Денисова Анастасия Андреевна, ИНБО-21-23
-- Вариант 1. Возвраты

CREATE TABLE lab.nf_1_customers (
    customer_id text NOT NULL,
    customer_city text NOT NULL,

    CONSTRAINT pk_nf_1_customers
        PRIMARY KEY (customer_id)
);

CREATE TABLE lab.nf_1_orders (
    order_id text NOT NULL,
    customer_id text NOT NULL,

    CONSTRAINT pk_nf_1_orders
        PRIMARY KEY (order_id),

    CONSTRAINT fk_nf_1_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES lab.nf_1_customers(customer_id)
);

CREATE TABLE lab.nf_1_reasons (
    reason_code integer NOT NULL,
    reason_name text NOT NULL,

    CONSTRAINT pk_nf_1_reasons
        PRIMARY KEY (reason_code),

    CONSTRAINT uq_nf_1_reason_name
        UNIQUE (reason_name)
);

CREATE TABLE lab.nf_1_products (
    product_id text NOT NULL,
    category_name text,

    CONSTRAINT pk_nf_1_products
        PRIMARY KEY (product_id)
);

CREATE TABLE lab.nf_1_returns (
    return_id integer NOT NULL,
    order_id text NOT NULL,
    reason_code integer NOT NULL,
    return_date timestamp NOT NULL,

    CONSTRAINT pk_nf_1_returns
        PRIMARY KEY (return_id),

    CONSTRAINT fk_nf_1_returns_order
        FOREIGN KEY (order_id)
        REFERENCES lab.nf_1_orders(order_id),

    CONSTRAINT fk_nf_1_returns_reason
        FOREIGN KEY (reason_code)
        REFERENCES lab.nf_1_reasons(reason_code)
);

CREATE TABLE lab.nf_1_return_items (
    return_id integer NOT NULL,
    product_id text NOT NULL,

    CONSTRAINT pk_nf_1_return_items
        PRIMARY KEY (return_id, product_id),

    CONSTRAINT fk_nf_1_items_return
        FOREIGN KEY (return_id)
        REFERENCES lab.nf_1_returns(return_id),

    CONSTRAINT fk_nf_1_items_product
        FOREIGN KEY (product_id)
        REFERENCES lab.nf_1_products(product_id)
);



-- Проверка создания нормализованных таблиц

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'lab'
  AND table_name LIKE 'nf_1_%'
ORDER BY table_name;




-- Задание 8. Заполнение тестовыми данными

INSERT INTO lab.nf_1_customers
    (customer_id, customer_city)
VALUES
    ('C001', 'sao paulo'),
    ('C002', 'rio de janeiro'),
    ('C003', 'belo horizonte');

INSERT INTO lab.nf_1_orders
    (order_id, customer_id)
VALUES
    ('O001', 'C001'),
    ('O002', 'C001'),
    ('O003', 'C002'),
    ('O004', 'C003');

INSERT INTO lab.nf_1_reasons
    (reason_code, reason_name)
VALUES
    (1, 'Брак товара'),
    (2, 'Повреждение при доставке'),
    (3, 'Несоответствие описанию');

INSERT INTO lab.nf_1_products
    (product_id, category_name)
VALUES
    ('P001', 'eletronicos'),
    ('P002', 'informatica_acessorios'),
    ('P003', 'beleza_saude');

INSERT INTO lab.nf_1_returns
    (return_id, order_id, reason_code, return_date)
VALUES
    (1, 'O001', 1, '2018-03-10'),
    (2, 'O002', 1, '2018-04-15'),
    (3, 'O003', 2, '2018-05-20'),
    (4, 'O004', 3, '2018-06-25');

INSERT INTO lab.nf_1_return_items
    (return_id, product_id)
VALUES
    (1, 'P001'),
    (1, 'P002'),
    (2, 'P001'),
    (3, 'P003'),
    (4, 'P002');



-- Проверка количества тестовых записей

SELECT 'nf_1_customers' AS table_name,
       count(*) AS rows_count
FROM lab.nf_1_customers

UNION ALL
SELECT 'nf_1_orders', count(*)
FROM lab.nf_1_orders

UNION ALL
SELECT 'nf_1_reasons', count(*)
FROM lab.nf_1_reasons

UNION ALL
SELECT 'nf_1_products', count(*)
FROM lab.nf_1_products

UNION ALL
SELECT 'nf_1_returns', count(*)
FROM lab.nf_1_returns

UNION ALL
SELECT 'nf_1_return_items', count(*)
FROM lab.nf_1_return_items;





-- Восстановление исходного отношения return_flat

SELECT r.return_id,
       o.order_id,
       c.customer_id,
       c.customer_city,
       rr.reason_code,
       rr.reason_name,
       p.product_id,
       p.category_name,
       r.return_date
FROM lab.nf_1_returns r
JOIN lab.nf_1_orders o
    ON r.order_id = o.order_id
JOIN lab.nf_1_customers c
    ON o.customer_id = c.customer_id
JOIN lab.nf_1_reasons rr
    ON r.reason_code = rr.reason_code
JOIN lab.nf_1_return_items ri
    ON r.return_id = ri.return_id
JOIN lab.nf_1_products p
    ON ri.product_id = p.product_id
ORDER BY r.return_id, p.product_id;





-- Демонстрация устранения аномалии обновления

UPDATE lab.nf_1_reasons
SET reason_name = 'Производственный брак'
WHERE reason_code = 1;

SELECT r.return_id,
       ri.product_id,
       rr.reason_code,
       rr.reason_name
FROM lab.nf_1_returns r
JOIN lab.nf_1_reasons rr
    ON r.reason_code = rr.reason_code
JOIN lab.nf_1_return_items ri
    ON r.return_id = ri.return_id
WHERE rr.reason_code = 1
ORDER BY r.return_id, ri.product_id;



-- Восстановление исходного названия причины

UPDATE lab.nf_1_reasons
SET reason_name = 'Брак товара'
WHERE reason_code = 1;



-- Вывод:
-- Исходное отношение декомпозировано на шесть таблиц.
-- Устранены частичные и транзитивные зависимости.
-- При принятых функциональных зависимостях
-- полученные отношения соответствуют 3НФ и НФБК.
-- Добавлены первичные и внешние ключи.
-- Исходное отношение восстановлено через JOIN.
-- Продемонстрировано устранение аномалии обновления:
-- изменение одной записи справочника отражается
-- во всех связанных строках результата запроса.

