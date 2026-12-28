CREATE TABLE dm.dim_date AS
SELECT to_char(d, 'YYYYMMDD')::int        AS date_key,
       d::date                             AS full_date,
       EXTRACT(YEAR FROM d)::int           AS year,
       EXTRACT(QUARTER FROM d)::int        AS quarter,
       EXTRACT(MONTH FROM d)::int          AS month,
       to_char(d, 'Mon')                   AS month_name,
       EXTRACT(ISODOW FROM d)::int         AS iso_weekday,
       EXTRACT(ISODOW FROM d) IN (6, 7)    AS is_weekend
FROM generate_series(DATE '2025-01-01', DATE '2026-12-31', INTERVAL '1 day') AS d;
ALTER TABLE dm.dim_date ADD PRIMARY KEY (date_key);

CREATE TABLE dm.dim_customer (
    customer_key  int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id   int  NOT NULL,          -- natural key from the app
    customer_name text NOT NULL,
    city          text,
    country       text NOT NULL,
    segment       text NOT NULL
);
INSERT INTO dm.dim_customer (customer_id, customer_name, city, country, segment)
SELECT customer_id, first_name || ' ' || last_name, city, country, segment
FROM customers ORDER BY customer_id;

CREATE TABLE dm.dim_product (
    product_key  int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id   int  NOT NULL,
    product_name text NOT NULL,
    category     text NOT NULL
);
INSERT INTO dm.dim_product (product_id, product_name, category)
SELECT product_id, product_name, category FROM products ORDER BY product_id;

CREATE TABLE dm.fact_order_line (
    date_key        int NOT NULL REFERENCES dm.dim_date,
    customer_key    int NOT NULL REFERENCES dm.dim_customer,
    product_key     int NOT NULL REFERENCES dm.dim_product,
    order_id        int NOT NULL,           -- degenerate dimension
    line_no         int NOT NULL,
    status          text NOT NULL,
    quantity        int NOT NULL,
    gross_amount    numeric(12,2) NOT NULL,
    discount_amount numeric(12,2) NOT NULL,
    net_amount      numeric(12,2) NOT NULL,
    PRIMARY KEY (order_id, line_no)         -- the grain: one row per order line
);
INSERT INTO dm.fact_order_line
SELECT to_char(o.order_date, 'YYYYMMDD')::int,
       dc.customer_key, dp.product_key, o.order_id, oi.line_no, o.status,
       oi.quantity,
       oi.quantity * oi.unit_price,
       round(oi.quantity * oi.unit_price * COALESCE(o.discount, 0), 2),
       oi.quantity * oi.unit_price
         - round(oi.quantity * oi.unit_price * COALESCE(o.discount, 0), 2)
FROM orders o
JOIN order_items oi     ON oi.order_id = o.order_id
JOIN dm.dim_customer dc ON dc.customer_id = o.customer_id
JOIN dm.dim_product dp  ON dp.product_id = oi.product_id;
SELECT (SELECT COUNT(*) FROM dm.dim_date) AS dim_date_rows,
       (SELECT COUNT(*) FROM dm.fact_order_line) AS fact_rows,
       (SELECT SUM(net_amount) FROM dm.fact_order_line) AS fact_net;
