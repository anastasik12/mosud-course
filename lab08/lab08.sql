
-- ПР8

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name = 'lab';



-- Практическая работа №8
-- ER-модель и расширение предметной области
-- Денисова Анастасия Андреевна, ИНБО-21-23
-- Вариант 1. Возвраты

-- Справочник причин возврата

CREATE TABLE lab.return_reasons (
    reason_code integer NOT NULL,
    reason_name text NOT NULL,

    CONSTRAINT pk_return_reasons
        PRIMARY KEY (reason_code),

    CONSTRAINT uq_return_reason_name
        UNIQUE (reason_name),

    CONSTRAINT ck_return_reason_name
        CHECK (length(trim(reason_name)) > 0)
);

-- Возвраты заказов

CREATE TABLE lab.returns (
    return_id integer NOT NULL,
    order_id text NOT NULL,
    reason_code integer NOT NULL,
    return_date timestamp NOT NULL,
    return_status text NOT NULL,

    CONSTRAINT pk_returns
        PRIMARY KEY (return_id),

    CONSTRAINT fk_returns_order
        FOREIGN KEY (order_id)
        REFERENCES olist.orders(order_id),

    CONSTRAINT fk_returns_reason
        FOREIGN KEY (reason_code)
        REFERENCES lab.return_reasons(reason_code),

    CONSTRAINT uq_returns_id_order
        UNIQUE (return_id, order_id),

    CONSTRAINT ck_return_status
        CHECK (return_status IN (
            'requested', 'approved', 'rejected', 'completed'
        ))
);

-- Возвращаемые товарные позиции

CREATE TABLE lab.return_items (
    return_item_id integer NOT NULL,
    return_id integer NOT NULL,
    order_id text NOT NULL,
    order_item_id integer NOT NULL,
    refund_amount numeric(10,2) NOT NULL,

    CONSTRAINT pk_return_items
        PRIMARY KEY (return_item_id),

    CONSTRAINT fk_return_items_return
        FOREIGN KEY (return_id, order_id)
        REFERENCES lab.returns(return_id, order_id),

    CONSTRAINT fk_return_items_order_item
        FOREIGN KEY (order_id, order_item_id)
        REFERENCES olist.order_items(order_id, order_item_id),

    CONSTRAINT uq_return_item
        UNIQUE (return_id, order_item_id),

    CONSTRAINT ck_refund_amount
        CHECK (refund_amount >= 0)
);


SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'lab'
ORDER BY table_name;


-- Заполнение справочника причин возврата

INSERT INTO lab.return_reasons (reason_code, reason_name)
VALUES
    (1, 'Брак товара'),
    (2, 'Повреждение при доставке'),
    (3, 'Несоответствие описанию'),
    (4, 'Ошибочный товар'),
    (5, 'Отказ покупателя');


-- Заполнение таблицы возвратов

INSERT INTO lab.returns (
    return_id, order_id, reason_code,
    return_date, return_status
)
SELECT
    row_number() OVER (ORDER BY t.order_id)::integer,
    t.order_id,
    row_number() OVER (ORDER BY t.order_id)::integer,
    t.order_delivered_customer_date + interval '3 days',
    'completed'
FROM (
    SELECT o.order_id,
           o.order_delivered_customer_date
    FROM olist.orders o
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND EXISTS (
          SELECT 1
          FROM olist.order_items oi
          WHERE oi.order_id = o.order_id
      )
    ORDER BY o.order_id
    LIMIT 5
) t;


-- Заполнение таблицы возвращаемых позиций

INSERT INTO lab.return_items (
    return_item_id, return_id, order_id,
    order_item_id, refund_amount
)
SELECT r.return_id,
       r.return_id,
       r.order_id,
       oi.order_item_id,
       oi.price
FROM lab.returns r
JOIN LATERAL (
    SELECT order_item_id, price
    FROM olist.order_items
    WHERE order_id = r.order_id
    ORDER BY order_item_id
    LIMIT 1
) oi ON true;


-- Проверка количества тестовых записей

SELECT 'return_reasons' AS table_name,
       count(*) AS rows_count
FROM lab.return_reasons
UNION ALL
SELECT 'returns', count(*)
FROM lab.returns
UNION ALL
SELECT 'return_items', count(*)
FROM lab.return_items;



-- Примеры нарушения ограничений

-- 1. Нарушение PRIMARY KEY
-- Причина возврата с reason_code = 1 уже существует.
-- Нарушается ограничение pk_return_reasons.

-- INSERT INTO lab.return_reasons (reason_code, reason_name)
-- VALUES (1, 'Другая причина');


-- 2. Нарушение FOREIGN KEY
-- Заказ с указанным order_id отсутствует в olist.orders.
-- Нарушается ограничение fk_returns_order.

-- INSERT INTO lab.returns (
--     return_id, order_id, reason_code,
--     return_date, return_status
-- )
-- VALUES (6, 'nonexistent_order', 1,
--         '2018-05-01', 'requested');


-- 3. Нарушение CHECK
-- Сумма возврата не может быть отрицательной.
-- Нарушается ограничение ck_refund_amount.

-- UPDATE lab.return_items
-- SET refund_amount = -100
-- WHERE return_item_id = 1;



-- Проверка структуры и ограничений таблиц

SELECT table_name,
       constraint_name,
       constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'lab'
  AND table_name IN (
      'returns', 'return_items', 'return_reasons'
  )
ORDER BY table_name, constraint_type, constraint_name;


-- Проверка ограничений NOT NULL

SELECT table_name,
       column_name,
       data_type,
       is_nullable
FROM information_schema.columns
WHERE table_schema = 'lab'
  AND table_name IN (
      'returns', 'return_items', 'return_reasons'
  )
ORDER BY table_name, ordinal_position;


-- Вывод:
-- Разработана ER-модель подсистемы возврата товаров.
-- Созданы три таблицы в схеме lab.
-- Реализованы связи с исходными таблицами Olist.
-- Добавлены ограничения PRIMARY KEY, FOREIGN KEY,
-- UNIQUE, CHECK и NOT NULL.
-- В каждую таблицу добавлено по 5 тестовых записей.
-- Подготовлены примеры нарушения ограничений.
-- Структура таблиц проверена через information_schema.
-- Построена ER-диаграмма средствами DBeaver.



