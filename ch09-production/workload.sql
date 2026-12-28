SELECT COUNT(*) FROM big_orders WHERE customer_id = 3 AND status = 'pending';
SELECT channel, SUM(amount) FROM big_orders WHERE order_date >= DATE '2026-01-01' GROUP BY channel;
SELECT * FROM big_orders WHERE order_id = 4242;
