WITH m AS (
  SELECT date_trunc('month', o.order_date) AS month, p.category,
         SUM(oi.quantity * oi.unit_price) AS gross
  FROM orders o
  JOIN order_items oi USING (order_id)
  JOIN products p USING (product_id)
  GROUP BY 1, 2)
SELECT month::date, category, gross
FROM (SELECT m.*, ROW_NUMBER() OVER (PARTITION BY month ORDER BY gross DESC) AS rn FROM m) t
WHERE rn = 1
ORDER BY month LIMIT 5;
