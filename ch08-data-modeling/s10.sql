-- Weekend share of revenue: a question the date dimension answers with one join
SELECT d.is_weekend, COUNT(DISTINCT f.order_id) AS orders,
       SUM(f.net_amount) AS net_revenue,
       ROUND(100.0 * SUM(f.net_amount) / SUM(SUM(f.net_amount)) OVER (), 1) AS pct
FROM dm.fact_order_line f
JOIN dm.dim_date d ON d.date_key = f.date_key
GROUP BY d.is_weekend ORDER BY d.is_weekend;
