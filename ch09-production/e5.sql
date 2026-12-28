WITH orders_fx (customer_id, order_date) AS (
  VALUES (1, DATE '2026-01-01'), (1, DATE '2026-01-11'), (1, DATE '2026-01-12'),
         (2, DATE '2026-03-05')
), actual AS (
  SELECT customer_id, order_date,
         order_date - LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS gap_days
  FROM orders_fx
), expected (customer_id, order_date, gap_days) AS (
  VALUES (1, DATE '2026-01-01', NULL::int), (1, DATE '2026-01-11', 10),
         (1, DATE '2026-01-12', 1), (2, DATE '2026-03-05', NULL)
)
SELECT 'missing' AS problem, * FROM (TABLE expected EXCEPT TABLE actual) m
UNION ALL
SELECT 'unexpected', * FROM (TABLE actual EXCEPT TABLE expected) u;
