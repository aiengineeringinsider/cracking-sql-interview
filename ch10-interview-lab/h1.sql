-- median completed fare per city without PERCENTILE_CONT
WITH ranked AS (
  SELECT city, fare,
         ROW_NUMBER() OVER (PARTITION BY city ORDER BY fare) AS rn,
         COUNT(*)     OVER (PARTITION BY city)               AS n
  FROM lab.trips
  WHERE status = 'completed'
)
SELECT city, n AS trips, AVG(fare)::numeric(6,2) AS median_fare
FROM ranked
WHERE rn IN ((n + 1) / 2, (n + 2) / 2)      -- one middle row if n is odd, two if even
GROUP BY city, n
ORDER BY city;
-- check
SELECT city, percentile_cont(0.5) WITHIN GROUP (ORDER BY fare) AS check_median
FROM lab.trips WHERE status = 'completed' GROUP BY city ORDER BY city;
SELECT city, array_agg(fare ORDER BY fare) FROM lab.trips WHERE status='completed' GROUP BY city;
