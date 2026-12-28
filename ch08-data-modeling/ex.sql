-- E1
SELECT d.iso_weekday, to_char(d.full_date, 'Dy') AS day,
       COUNT(DISTINCT f.order_id) AS orders, SUM(f.net_amount) AS net_revenue
FROM dm.fact_order_line f JOIN dm.dim_date d USING (date_key)
GROUP BY d.iso_weekday, to_char(d.full_date, 'Dy')
ORDER BY d.iso_weekday;
-- E2
SELECT e.full_name, COUNT(*) AS people_below
FROM dm.employee_paths p JOIN employees e ON e.employee_id = p.ancestor_id
WHERE p.depth > 0
GROUP BY e.full_name ORDER BY people_below DESC, e.full_name;
-- E3
WITH fact AS (
  SELECT d.year, d.month, SUM(f.net_amount) AS net
  FROM dm.fact_order_line f JOIN dm.dim_date d USING (date_key)
  GROUP BY d.year, d.month),
src AS (
  SELECT EXTRACT(YEAR FROM o.order_date)::int AS year,
         EXTRACT(MONTH FROM o.order_date)::int AS month,
         SUM(oi.quantity * oi.unit_price
             - round(oi.quantity * oi.unit_price * COALESCE(o.discount, 0), 2)) AS net
  FROM orders o JOIN order_items oi USING (order_id)
  GROUP BY 1, 2)
SELECT COALESCE(f.year, s.year) AS year, COALESCE(f.month, s.month) AS month,
       f.net AS fact_net, s.net AS source_net
FROM fact f FULL JOIN src s ON s.year = f.year AND s.month = f.month
WHERE f.net IS DISTINCT FROM s.net;
-- E4
SELECT m::date AS month, p.plan_name, COUNT(s.subscription_id) AS active
FROM generate_series(DATE '2026-05-01', DATE '2026-09-01', INTERVAL '1 month') m
CROSS JOIN dm.plans p
LEFT JOIN dm.subscriptions s ON s.plan_id = p.plan_id AND s.active_during @> m::date
GROUP BY m, p.plan_name ORDER BY m, p.plan_name;
-- E5
SELECT o.order_id, o.order_date::date, v.city
FROM orders o
JOIN dm.dim_customer_v v ON v.customer_id = o.customer_id
 AND o.order_date >= v.valid_from AND o.order_date < v.valid_to
WHERE o.customer_id = 2 ORDER BY o.order_date;
