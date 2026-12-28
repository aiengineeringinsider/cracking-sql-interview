SET max_parallel_workers_per_gather = 0;
EXPLAIN (ANALYZE, COSTS OFF)
SELECT order_id, customer_id, order_date, amount
FROM big_orders
WHERE channel = 'app' AND status = 'pending'
ORDER BY order_date DESC
LIMIT 20;
CREATE INDEX big_orders_ch_st_date ON big_orders (channel, status, order_date DESC);
ANALYZE big_orders;
EXPLAIN (ANALYZE, COSTS OFF)
SELECT order_id, customer_id, order_date, amount
FROM big_orders
WHERE channel = 'app' AND status = 'pending'
ORDER BY order_date DESC
LIMIT 20;
