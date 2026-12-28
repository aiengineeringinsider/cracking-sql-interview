SELECT setseed(0.42);
CREATE TABLE big_orders AS
SELECT g AS order_id,
       1 + floor(random() * 12)::int AS customer_id,
       date_trunc('minute', TIMESTAMP '2024-01-01'
         + random() * INTERVAL '1095 days') AS order_date,
       CASE WHEN r < 0.70 THEN 'delivered' WHEN r < 0.85 THEN 'shipped'
            WHEN r < 0.91 THEN 'returned' WHEN r < 0.98 THEN 'cancelled'
            ELSE 'pending' END AS status,
       (ARRAY['web','app','store'])[1 + floor(random() * 3)::int] AS channel,
       round((20 + random() * 1980)::numeric, 2) AS amount
FROM (SELECT g, random() AS r FROM generate_series(1, 200000) AS g) s;
ALTER TABLE big_orders ADD PRIMARY KEY (order_id);
VACUUM ANALYZE big_orders;
