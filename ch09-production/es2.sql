CREATE STATISTICS deliveries_city_country (dependencies) ON city, country FROM deliveries;
ANALYZE deliveries;
EXPLAIN (ANALYZE, TIMING OFF, SUMMARY OFF)
SELECT * FROM deliveries WHERE city = 'city_42' AND country = 'country_2';
SELECT dependencies FROM pg_stats_ext WHERE statistics_name = 'deliveries_city_country';
