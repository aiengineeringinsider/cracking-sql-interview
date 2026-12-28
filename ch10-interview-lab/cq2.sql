SELECT order_id, customer_id, order_date::date AS order_day, previous_order, days_after
FROM (
  SELECT o.order_id, o.customer_id, o.order_date,
         p.order_id AS previous_order,
         o.order_date::date - p.order_date::date AS days_after
  FROM orders o
  JOIN orders p
    ON  p.customer_id = o.customer_id
    AND p.order_date  <  o.order_date
    AND p.order_date  >= o.order_date - INTERVAL '10 days'
) t
ORDER BY order_date;
SELECT order_id, date_trunc('month', order_date)::date AS month,
       SUM(order_id - 1000) OVER (ORDER BY date_trunc('month', order_date)) AS range_default,
       SUM(order_id - 1000) OVER (ORDER BY date_trunc('month', order_date), order_id
                                  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_frame
FROM orders ORDER BY order_id LIMIT 6;
