SET max_parallel_workers_per_gather = 0;
DROP STATISTICS IF EXISTS deliveries_city_country;
ANALYZE deliveries;
EXPLAIN (ANALYZE, TIMING OFF, SUMMARY OFF)
SELECT * FROM deliveries WHERE city = 'city_42' AND country = 'country_2';
EXPLAIN (ANALYZE, TIMING OFF, SUMMARY OFF)
SELECT city, country, COUNT(*) FROM deliveries GROUP BY city, country;
CREATE STATISTICS deliveries_city_country (dependencies, ndistinct)
    ON city, country FROM deliveries;
ANALYZE deliveries;
EXPLAIN (ANALYZE, TIMING OFF, SUMMARY OFF)
SELECT * FROM deliveries WHERE city = 'city_42' AND country = 'country_2';
EXPLAIN (ANALYZE, TIMING OFF, SUMMARY OFF)
SELECT city, country, COUNT(*) FROM deliveries GROUP BY city, country;
