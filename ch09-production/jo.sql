SET max_parallel_workers_per_gather = 0;
CREATE INDEX IF NOT EXISTS big_orders_customer ON big_orders (customer_id);
ANALYZE big_orders;
CREATE TEMP TABLE vip (customer_id int PRIMARY KEY);
INSERT INTO vip VALUES (3);
ANALYZE vip;
\echo === default
EXPLAIN (ANALYZE, COSTS OFF, SUMMARY ON)
SELECT c.segment, COUNT(*), SUM(o.amount)
FROM big_orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN vip v       ON v.customer_id = c.customer_id
GROUP BY c.segment;
\echo === collapse 1
SET join_collapse_limit = 1;
EXPLAIN (ANALYZE, COSTS OFF, SUMMARY ON)
SELECT c.segment, COUNT(*), SUM(o.amount)
FROM big_orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN vip v       ON v.customer_id = c.customer_id
GROUP BY c.segment;
