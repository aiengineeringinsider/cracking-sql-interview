-- Each test returns the rows that FAIL. An empty result means the test passed.
WITH
t_unique_email AS (
  SELECT 'unique: customers.email (normalized)' AS test, COUNT(*) AS failures
  FROM (SELECT lower(trim(email)) FROM customers
        WHERE email IS NOT NULL GROUP BY 1 HAVING COUNT(*) > 1) f),
t_not_null_email AS (
  SELECT 'not_null: customers.email', COUNT(*)
  FROM customers WHERE email IS NULL OR trim(email) = ''),
t_relationship AS (
  SELECT 'relationships: order_items.product_id -> products', COUNT(*)
  FROM order_items oi LEFT JOIN products p USING (product_id)
  WHERE p.product_id IS NULL),
t_accepted_values AS (
  SELECT 'accepted_values: orders.status', COUNT(*)
  FROM orders
  WHERE status NOT IN ('pending','shipped','delivered','cancelled','returned')),
t_freshness AS (
  SELECT 'freshness: newest order within 7 days of 2026-11-30', COUNT(*)
  FROM (SELECT MAX(order_date) AS newest FROM orders) f
  WHERE newest < TIMESTAMP '2026-11-30' - INTERVAL '7 days'),
t_row_count AS (
  SELECT 'volume: at least 25 orders', COUNT(*)
  FROM (SELECT COUNT(*) AS n FROM orders) f WHERE n < 25)
SELECT * FROM t_unique_email   UNION ALL SELECT * FROM t_not_null_email
UNION ALL SELECT * FROM t_relationship UNION ALL SELECT * FROM t_accepted_values
UNION ALL SELECT * FROM t_freshness    UNION ALL SELECT * FROM t_row_count;
