BEGIN;
DELETE FROM dm.order_lines_flat
WHERE order_id IN (SELECT order_id FROM dm.order_lines_flat WHERE customer_id = 6);
SELECT COUNT(*) FILTER (WHERE customer_id = 6) AS rows_for_lucas,
       COUNT(DISTINCT customer_id)             AS customers_left
FROM dm.order_lines_flat;
ROLLBACK;
