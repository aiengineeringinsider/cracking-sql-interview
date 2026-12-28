CREATE SCHEMA dm;
CREATE TABLE dm.order_lines_flat AS
SELECT o.order_id, oi.line_no, o.order_date::date AS order_date, o.status,
       c.customer_id, c.first_name || ' ' || c.last_name AS customer_name,
       c.email, c.city, c.country,
       p.product_id, p.product_name, p.category,
       oi.quantity, oi.unit_price
FROM orders o
JOIN customers c    ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id;

SELECT COUNT(*) AS line_rows,
       COUNT(DISTINCT customer_id) AS customers,
       COUNT(*) FILTER (WHERE customer_id = 2) AS rows_holding_customer_2_email
FROM dm.order_lines_flat;

BEGIN;
UPDATE dm.order_lines_flat
SET    email = 'liam@okafor.dev'
WHERE  order_id = (SELECT MAX(order_id) FROM dm.order_lines_flat
                   WHERE customer_id = 2);

SELECT customer_id, COUNT(DISTINCT email) AS emails_on_file,
       string_agg(DISTINCT email, ', ') AS which
FROM   dm.order_lines_flat
WHERE  customer_id = 2
GROUP  BY customer_id;
ROLLBACK;

BEGIN;
DELETE FROM dm.order_lines_flat
WHERE order_id IN (SELECT order_id FROM dm.order_lines_flat WHERE customer_id = 6);
SELECT COUNT(*) FILTER (WHERE customer_id = 6) AS rows_for_lucas,
       COUNT(DISTINCT customer_id)             AS customers_left
FROM dm.order_lines_flat;
ROLLBACK;

SELECT 'order_id -> order_date' AS dependency,
       COUNT(*) FILTER (WHERE n > 1) AS violating_keys
FROM (SELECT order_id, COUNT(DISTINCT order_date) AS n
      FROM dm.order_lines_flat GROUP BY order_id) t
UNION ALL
SELECT 'product_id -> unit_price',
       COUNT(*) FILTER (WHERE n > 1)
FROM (SELECT product_id, COUNT(DISTINCT unit_price) AS n
      FROM dm.order_lines_flat GROUP BY product_id) t
UNION ALL
SELECT 'city -> country',
       COUNT(*) FILTER (WHERE n > 1)
FROM (SELECT city, COUNT(DISTINCT country) AS n
      FROM dm.order_lines_flat WHERE city IS NOT NULL GROUP BY city) t;

CREATE TABLE dm.n_customers AS
  SELECT DISTINCT customer_id, customer_name, email, city, country
  FROM dm.order_lines_flat;
CREATE TABLE dm.n_products AS
  SELECT DISTINCT product_id, product_name, category FROM dm.order_lines_flat;
CREATE TABLE dm.n_orders AS
  SELECT DISTINCT order_id, order_date, status, customer_id FROM dm.order_lines_flat;
CREATE TABLE dm.n_order_lines AS
  SELECT order_id, line_no, product_id, quantity, unit_price FROM dm.order_lines_flat;

WITH rebuilt AS (
  SELECT o.order_id, l.line_no, o.order_date, o.status,
         c.customer_id, c.customer_name, c.email, c.city, c.country,
         p.product_id, p.product_name, p.category, l.quantity, l.unit_price
  FROM dm.n_order_lines l
  JOIN dm.n_orders o    USING (order_id)
  JOIN dm.n_customers c USING (customer_id)
  JOIN dm.n_products p  USING (product_id))
SELECT (SELECT COUNT(*)
        FROM (TABLE dm.order_lines_flat EXCEPT ALL TABLE rebuilt) a) AS missing,
       (SELECT COUNT(*)
        FROM (TABLE rebuilt EXCEPT ALL TABLE dm.order_lines_flat) b) AS extra;

CREATE TABLE dm.k_bigint (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, payload int);
CREATE TABLE dm.k_uuid   (id uuid DEFAULT gen_random_uuid() PRIMARY KEY, payload int);
INSERT INTO dm.k_bigint (payload) SELECT g FROM generate_series(1, 200000) g;
INSERT INTO dm.k_uuid   (payload) SELECT g FROM generate_series(1, 200000) g;
SELECT 'bigint identity' AS key_type,
       pg_size_pretty(pg_relation_size('dm.k_bigint_pkey')) AS pk_index_size
UNION ALL
SELECT 'uuid v4', pg_size_pretty(pg_relation_size('dm.k_uuid_pkey'));

CREATE TABLE dm.employee_paths (
    ancestor_id   int NOT NULL REFERENCES employees,
    descendant_id int NOT NULL REFERENCES employees,
    depth         int NOT NULL CHECK (depth >= 0),
    PRIMARY KEY (ancestor_id, descendant_id)
);
INSERT INTO dm.employee_paths
WITH RECURSIVE walk AS (
    SELECT employee_id AS ancestor_id, employee_id AS descendant_id, 0 AS depth
    FROM employees
    UNION ALL
    SELECT w.ancestor_id, e.employee_id, w.depth + 1
    FROM walk w
    JOIN employees e ON e.manager_id = w.descendant_id
)
SELECT * FROM walk;                       -- INSERT 0 29

-- Everyone under Alan Chen (2), with no recursion at query time
SELECT e.full_name, e.title, p.depth
FROM dm.employee_paths p
JOIN employees e ON e.employee_id = p.descendant_id
WHERE p.ancestor_id = 2 AND p.depth > 0
ORDER BY p.depth, e.full_name;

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
ALTER TABLE dm.dim_date ADD PRIMARY KEY (date_key);        -- 730 rows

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
CREATE TABLE dm.dim_product (product_key int GENERATED ALWAYS AS IDENTITY PRIMARY KEY, product_id int NOT NULL, product_name text NOT NULL, category text NOT NULL);
INSERT INTO dm.dim_product (product_id, product_name, category) SELECT product_id, product_name, category FROM products ORDER BY product_id;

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

SELECT (SELECT COUNT(*) FROM dm.fact_order_line)       AS fact_rows,
       (SELECT SUM(net_amount) FROM dm.fact_order_line) AS fact_net;

SELECT d.year, d.quarter, p.category,
       SUM(f.quantity)   AS units,
       SUM(f.net_amount) AS net_revenue
FROM dm.fact_order_line f
JOIN dm.dim_date d    ON d.date_key = f.date_key
JOIN dm.dim_product p ON p.product_key = f.product_key
WHERE f.status IN ('delivered', 'shipped')
GROUP BY d.year, d.quarter, p.category
ORDER BY d.year, d.quarter, net_revenue DESC;

SELECT d.is_weekend, COUNT(DISTINCT f.order_id) AS orders,
       SUM(f.net_amount) AS net_revenue,
       ROUND(100.0 * SUM(f.net_amount) / SUM(SUM(f.net_amount)) OVER (), 1) AS pct
FROM dm.fact_order_line f
JOIN dm.dim_date d ON d.date_key = f.date_key
GROUP BY d.is_weekend ORDER BY d.is_weekend;

CREATE TABLE dm.fact_stock_daily (
    snapshot_date date NOT NULL,
    product_id    int  NOT NULL,
    on_hand       int  NOT NULL,
    PRIMARY KEY (snapshot_date, product_id)   -- grain: product per day
);
INSERT INTO dm.fact_stock_daily VALUES
 ('2026-11-28', 103, 10), ('2026-11-28', 105, 4),
 ('2026-11-29', 103,  8), ('2026-11-29', 105, 4),
 ('2026-11-30', 103,  5), ('2026-11-30', 105, 2);

SELECT product_id,
       SUM(on_hand)                                          AS wrong_sum_over_days,
       ROUND(AVG(on_hand), 2)                                AS avg_daily_stock,
       (array_agg(on_hand ORDER BY snapshot_date DESC))[1]   AS closing_stock
FROM dm.fact_stock_daily
GROUP BY product_id ORDER BY product_id;

BEGIN;
UPDATE dm.dim_customer SET city = 'London' WHERE customer_id = 2;
SELECT c.city, SUM(f.net_amount) AS net_revenue
FROM dm.fact_order_line f JOIN dm.dim_customer c USING (customer_key)
WHERE c.city IN ('Lagos', 'London')
GROUP BY c.city;
ROLLBACK;

CREATE TABLE dm.dim_customer_v (
    customer_key int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id  int  NOT NULL,
    city         text,
    valid_from   date NOT NULL,
    valid_to     date NOT NULL DEFAULT DATE '9999-12-31',
    is_current   boolean NOT NULL DEFAULT true
);
INSERT INTO dm.dim_customer_v (customer_id, city, valid_from)
SELECT customer_id, city, DATE '2025-01-01' FROM customers ORDER BY customer_id;

UPDATE dm.dim_customer_v SET valid_to = DATE '2026-07-01', is_current = false
WHERE customer_id = 2 AND is_current;
INSERT INTO dm.dim_customer_v (customer_id, city, valid_from)
VALUES (2, 'London', DATE '2026-07-01');

SELECT v.city,
       SUM(oi.quantity * oi.unit_price * (1 - COALESCE(o.discount, 0)))::numeric(12,2)
         AS net_revenue
FROM orders o
JOIN order_items oi     ON oi.order_id = o.order_id
JOIN dm.dim_customer_v v
  ON  v.customer_id = o.customer_id
  AND o.order_date >= v.valid_from
  AND o.order_date <  v.valid_to
WHERE o.customer_id = 2
GROUP BY v.city ORDER BY v.city;

CREATE EXTENSION IF NOT EXISTS btree_gist;   -- lets GiST compare plain ints with =
CREATE TABLE dm.plans (
    plan_id     smallint PRIMARY KEY,
    plan_name   text NOT NULL UNIQUE,
    monthly_fee numeric(8,2) NOT NULL CHECK (monthly_fee >= 0)
);
CREATE TABLE dm.subscriptions (
    subscription_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id     int      NOT NULL REFERENCES customers,
    plan_id         smallint NOT NULL REFERENCES dm.plans,
    active_during   daterange NOT NULL CHECK (NOT isempty(active_during)),
    -- one customer can never hold two subscriptions on the same day
    EXCLUDE USING gist (customer_id WITH =, active_during WITH &&)
);
INSERT INTO dm.plans VALUES (1, 'Plus', 9.00), (2, 'Pro', 19.00);
INSERT INTO dm.subscriptions (customer_id, plan_id, active_during) VALUES
  (2,  1, daterange('2026-01-01', '2026-06-01')),   -- Plus, January to May
  (2,  2, daterange('2026-06-01', NULL)),           -- upgrade to Pro, still active
  (10, 1, daterange('2026-03-15', '2026-09-15')),
  (5,  2, daterange('2026-08-01', NULL));

SELECT m::date AS month,
       COUNT(s.subscription_id)        AS active_subs,
       COALESCE(SUM(p.monthly_fee), 0) AS mrr
FROM generate_series(DATE '2026-01-01', DATE '2026-12-01', INTERVAL '1 month') AS m
LEFT JOIN dm.subscriptions s ON s.active_during @> m::date
LEFT JOIN dm.plans p         ON p.plan_id = s.plan_id
GROUP BY m ORDER BY m;

SELECT lower(trim(email)) AS email_norm,
       COUNT(DISTINCT customer_id) AS customers
FROM customers
WHERE email IS NOT NULL
GROUP BY lower(trim(email))
HAVING COUNT(DISTINCT customer_id) > 1;

SELECT d.iso_weekday, to_char(d.full_date, 'Dy') AS day,
       COUNT(DISTINCT f.order_id) AS orders, SUM(f.net_amount) AS net_revenue
FROM dm.fact_order_line f JOIN dm.dim_date d USING (date_key)
GROUP BY d.iso_weekday, to_char(d.full_date, 'Dy')
ORDER BY d.iso_weekday;

SELECT e.full_name, COUNT(*) AS people_below
FROM dm.employee_paths p JOIN employees e ON e.employee_id = p.ancestor_id
WHERE p.depth > 0
GROUP BY e.full_name ORDER BY people_below DESC, e.full_name;

WITH fact AS (
  SELECT d.year, d.month, SUM(f.net_amount) AS net
  FROM dm.fact_order_line f JOIN dm.dim_date d USING (date_key)
  GROUP BY d.year, d.month),
src AS (
  SELECT EXTRACT(YEAR FROM o.order_date)::int  AS year,
         EXTRACT(MONTH FROM o.order_date)::int AS month,
         SUM(oi.quantity * oi.unit_price
             - round(oi.quantity * oi.unit_price * COALESCE(o.discount, 0), 2)) AS net
  FROM orders o JOIN order_items oi USING (order_id)
  GROUP BY 1, 2)
SELECT COALESCE(f.year, s.year) AS year, COALESCE(f.month, s.month) AS month,
       f.net AS fact_net, s.net AS source_net
FROM fact f FULL JOIN src s ON s.year = f.year AND s.month = f.month
WHERE f.net IS DISTINCT FROM s.net;

SELECT m::date AS month, p.plan_name, COUNT(s.subscription_id) AS active
FROM generate_series(DATE '2026-05-01', DATE '2026-09-01', INTERVAL '1 month') m
CROSS JOIN dm.plans p
LEFT JOIN dm.subscriptions s ON s.plan_id = p.plan_id AND s.active_during @> m::date
GROUP BY m, p.plan_name ORDER BY m, p.plan_name;

SELECT o.order_id, o.order_date::date, v.city
FROM orders o
JOIN dm.dim_customer_v v ON v.customer_id = o.customer_id
 AND o.order_date >= v.valid_from AND o.order_date < v.valid_to
WHERE o.customer_id = 2 ORDER BY o.order_date;
