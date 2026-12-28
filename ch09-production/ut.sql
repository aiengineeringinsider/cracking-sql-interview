-- A unit test for a metric: fixed input rows, fixed expected output, EXCEPT both ways
WITH orders_fx (order_id, discount) AS (
  VALUES (1, 0.10), (2, NULL), (3, 0.00)
), items_fx (order_id, quantity, unit_price) AS (
  VALUES (1, 2, 50.00), (2, 1, 80.00), (3, 3, 10.00)
), actual AS (
  SELECT o.order_id,
         SUM(i.quantity * i.unit_price * (1 - COALESCE(o.discount, 0)))::numeric(10,2) AS net
  FROM orders_fx o JOIN items_fx i USING (order_id)
  GROUP BY o.order_id
), expected (order_id, net) AS (
  VALUES (1, 90.00), (2, 80.00), (3, 30.00)
)
SELECT 'missing' AS problem, * FROM (TABLE expected EXCEPT TABLE actual) m
UNION ALL
SELECT 'unexpected', * FROM (TABLE actual EXCEPT TABLE expected) u;
