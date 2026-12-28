DROP SCHEMA IF EXISTS dm CASCADE;
CREATE SCHEMA dm;
CREATE TABLE dm.order_lines_flat AS
SELECT o.order_id, oi.line_no, o.order_date::date AS order_date, o.status,
       c.customer_id, c.first_name || ' ' || c.last_name AS customer_name,
       c.email, c.city, c.country,
       p.product_id, p.product_name, p.category,
       oi.quantity, oi.unit_price
FROM orders o
JOIN customers c   ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p    ON p.product_id = oi.product_id;
SELECT COUNT(*) AS line_rows,
       COUNT(DISTINCT customer_id) AS customers,
       COUNT(*) FILTER (WHERE customer_id = 2) AS rows_holding_customer_2_email
FROM dm.order_lines_flat;
