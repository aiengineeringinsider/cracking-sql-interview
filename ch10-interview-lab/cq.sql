-- Ch3: repeat orders within 7 days, non-equi self join
SELECT o.order_id, o.customer_id, o.order_date::date AS order_day,
       p.order_id AS previous_order, (o.order_date::date - p.order_date::date) AS days_after
FROM orders o
JOIN orders p
  ON  p.customer_id = o.customer_id
  AND p.order_date  <  o.order_date
  AND p.order_date  >= o.order_date - INTERVAL '7 days'
ORDER BY o.order_date;
-- Ch4: ties in a running total
SELECT order_date::date AS day, COUNT(*) FROM orders GROUP BY 1 HAVING COUNT(*)>1;
