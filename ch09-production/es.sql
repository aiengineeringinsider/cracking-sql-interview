SELECT setseed(0.7);
CREATE TABLE deliveries AS
SELECT g AS delivery_id,
       'city_' || c AS city,
       'country_' || (c % 10) AS country      -- each city sits in exactly one country
FROM (SELECT g, floor(random() * 100)::int AS c
      FROM generate_series(1, 200000) g) s;
ANALYZE deliveries;
EXPLAIN (ANALYZE, TIMING OFF, SUMMARY OFF)
SELECT * FROM deliveries WHERE city = 'city_42' AND country = 'country_2';
