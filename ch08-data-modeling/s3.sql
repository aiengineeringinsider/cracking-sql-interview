-- functional dependency checks: does X determine Y in this data?
SELECT 'order_id -> order_date' AS dependency,
       COUNT(*) FILTER (WHERE n > 1) AS violating_keys
FROM (SELECT order_id, COUNT(DISTINCT order_date) AS n
      FROM dm.order_lines_flat GROUP BY order_id) t
UNION ALL
SELECT 'product_id -> unit_price',
       COUNT(*) FILTER (WHERE n > 1)
FROM (SELECT product_id, COUNT(DISTINCT unit_price) AS n
      FROM dm.order_lines_flat GROUP BY product_id) t
UNION ALL
SELECT 'city -> country',
       COUNT(*) FILTER (WHERE n > 1)
FROM (SELECT city, COUNT(DISTINCT country) AS n
      FROM dm.order_lines_flat WHERE city IS NOT NULL GROUP BY city) t;
