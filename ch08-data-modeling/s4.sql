CREATE TABLE dm.n_customers AS
  SELECT DISTINCT customer_id, customer_name, email, city, country FROM dm.order_lines_flat;
CREATE TABLE dm.n_products AS
  SELECT DISTINCT product_id, product_name, category FROM dm.order_lines_flat;
CREATE TABLE dm.n_orders AS
  SELECT DISTINCT order_id, order_date, status, customer_id FROM dm.order_lines_flat;
CREATE TABLE dm.n_order_lines AS
  SELECT order_id, line_no, product_id, quantity, unit_price FROM dm.order_lines_flat;

SELECT 'n_customers' AS t, COUNT(*) FROM dm.n_customers UNION ALL
SELECT 'n_products',  COUNT(*) FROM dm.n_products  UNION ALL
SELECT 'n_orders',    COUNT(*) FROM dm.n_orders    UNION ALL
SELECT 'n_order_lines', COUNT(*) FROM dm.n_order_lines;

-- Lossless check: rebuild the flat table and compare both ways
WITH rebuilt AS (
  SELECT o.order_id, l.line_no, o.order_date, o.status,
         c.customer_id, c.customer_name, c.email, c.city, c.country,
         p.product_id, p.product_name, p.category, l.quantity, l.unit_price
  FROM dm.n_order_lines l
  JOIN dm.n_orders o    USING (order_id)
  JOIN dm.n_customers c USING (customer_id)
  JOIN dm.n_products p  USING (product_id))
SELECT (SELECT COUNT(*) FROM (TABLE dm.order_lines_flat EXCEPT ALL TABLE rebuilt) a) AS missing,
       (SELECT COUNT(*) FROM (TABLE rebuilt EXCEPT ALL TABLE dm.order_lines_flat) b) AS extra;
