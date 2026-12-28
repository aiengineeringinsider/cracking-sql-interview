-- Ch7: carry the last known price forward over a daily spine
WITH price_changes (product_id, changed_on, new_price) AS (
  VALUES (103, DATE '2026-11-01', 89.00),
         (103, DATE '2026-11-04', 79.00),
         (103, DATE '2026-11-07', 85.00)
), days AS (
  SELECT d::date AS day
  FROM generate_series(DATE '2026-11-01', DATE '2026-11-08', INTERVAL '1 day') AS d
), joined AS (
  SELECT d.day, p.new_price,
         COUNT(p.new_price) OVER (ORDER BY d.day) AS grp   -- grows only on change days
  FROM days d
  LEFT JOIN price_changes p ON p.changed_on = d.day
)
SELECT day, new_price,
       MAX(new_price) OVER (PARTITION BY grp) AS price_in_effect
FROM joined
ORDER BY day;
