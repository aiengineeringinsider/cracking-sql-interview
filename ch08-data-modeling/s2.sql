BEGIN;
UPDATE dm.order_lines_flat
SET    email = 'liam@okafor.dev'
WHERE  order_id = (SELECT MAX(order_id) FROM dm.order_lines_flat WHERE customer_id = 2);

SELECT customer_id, COUNT(DISTINCT email) AS emails_on_file,
       string_agg(DISTINCT email, ', ') AS which
FROM   dm.order_lines_flat
WHERE  customer_id = 2
GROUP  BY customer_id;
ROLLBACK;
