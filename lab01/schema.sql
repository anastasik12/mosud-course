CREATE SCHEMA IF NOT EXISTS olist;
CREATE SCHEMA IF NOT EXISTS lab;

-- olist.customers определение

-- Drop table

-- DROP TABLE olist.customers;

CREATE TABLE olist.customers (
	customer_id text NOT NULL,
	customer_unique_id text NULL,
	customer_zip_code_prefix int4 NULL,
	customer_city text NULL,
	customer_state text NULL,
	CONSTRAINT pk_customers PRIMARY KEY (customer_id)
);


-- olist.geolocation определение

-- Drop table

-- DROP TABLE olist.geolocation;

CREATE TABLE olist.geolocation (
	geolocation_zip_code_prefix int4 NULL,
	geolocation_lat numeric(12, 8) NULL,
	geolocation_lng numeric(12, 8) NULL,
	geolocation_city text NULL,
	geolocation_state text NULL
);


-- olist.product_category_name_translation определение

-- Drop table

-- DROP TABLE olist.product_category_name_translation;

CREATE TABLE olist.product_category_name_translation (
	product_category_name text NOT NULL,
	product_category_name_english text NULL,
	CONSTRAINT pk_category_translation PRIMARY KEY (product_category_name)
);


-- olist.products определение

-- Drop table

-- DROP TABLE olist.products;

CREATE TABLE olist.products (
	product_id text NOT NULL,
	product_category_name text NULL,
	product_name_lenght int4 NULL,
	product_description_lenght int4 NULL,
	product_photos_qty int4 NULL,
	product_weight_g int4 NULL,
	product_length_cm int4 NULL,
	product_height_cm int4 NULL,
	product_width_cm int4 NULL,
	CONSTRAINT pk_products PRIMARY KEY (product_id)
);


-- olist.sellers определение

-- Drop table

-- DROP TABLE olist.sellers;

CREATE TABLE olist.sellers (
	seller_id text NOT NULL,
	seller_zip_code_prefix int4 NULL,
	seller_city text NULL,
	seller_state text NULL,
	CONSTRAINT pk_sellers PRIMARY KEY (seller_id)
);


-- olist.orders определение

-- Drop table

-- DROP TABLE olist.orders;

CREATE TABLE olist.orders (
	order_id text NOT NULL,
	customer_id text NOT NULL,
	order_status text NULL,
	order_purchase_timestamp timestamp NULL,
	order_approved_at timestamp NULL,
	order_delivered_carrier_date timestamp NULL,
	order_delivered_customer_date timestamp NULL,
	order_estimated_delivery_date timestamp NULL,
	CONSTRAINT pk_orders PRIMARY KEY (order_id),
	CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES olist.customers(customer_id)
);


-- olist.order_items определение

-- Drop table

-- DROP TABLE olist.order_items;

CREATE TABLE olist.order_items (
	order_id text NOT NULL,
	order_item_id int4 NOT NULL,
	product_id text NOT NULL,
	seller_id text NOT NULL,
	shipping_limit_date timestamp NULL,
	price numeric(10, 2) NULL,
	freight_value numeric(10, 2) NULL,
	CONSTRAINT pk_order_items PRIMARY KEY (order_id, order_item_id),
	CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES olist.orders(order_id),
	CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES olist.products(product_id),
	CONSTRAINT fk_items_seller FOREIGN KEY (seller_id) REFERENCES olist.sellers(seller_id)
);


-- olist.order_payments определение

-- Drop table

-- DROP TABLE olist.order_payments;

CREATE TABLE olist.order_payments (
	order_id text NOT NULL,
	payment_sequential int4 NOT NULL,
	payment_type text NULL,
	payment_installments int4 NULL,
	payment_value numeric(10, 2) NULL,
	CONSTRAINT pk_order_payments PRIMARY KEY (order_id, payment_sequential),
	CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES olist.orders(order_id)
);


-- olist.order_reviews определение

-- Drop table

-- DROP TABLE olist.order_reviews;

CREATE TABLE olist.order_reviews (
	review_id text NOT NULL,
	order_id text NOT NULL,
	review_score int2 NULL,
	review_comment_title text NULL,
	review_comment_message text NULL,
	review_creation_date timestamp NULL,
	review_answer_timestamp timestamp NULL,
	CONSTRAINT pk_order_reviews PRIMARY KEY (review_id, order_id),
	CONSTRAINT fk_reviews_order FOREIGN KEY (order_id) REFERENCES olist.orders(order_id)
);