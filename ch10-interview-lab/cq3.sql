WITH ov AS (
  SELECT o.order_id, date_trunc('month', o.order_date)::date AS month,
         SUM(oi.quantity * oi.unit_price) AS gross
  FROM orders o JOIN order_items oi USING (order_id)
  GROUP BY o.order_id, o.order_date
)
SELECT order_id, month, gross,
       SUM(gross) OVER (ORDER BY month)                       AS running_default,
       SUM(gross) OVER (ORDER BY month, order_id
                        ROWS BETWEEN UNBOUNDED PRECEDING
                                 AND CURRENT ROW)             AS running_rows
FROM ov
ORDER BY month, order_id
LIMIT 6;
