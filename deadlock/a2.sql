BEGIN;
SELECT product_id FROM inventory
WHERE product_id IN (103, 105) ORDER BY product_id FOR UPDATE;
SELECT pg_sleep(1);
UPDATE inventory SET on_hand = on_hand - 1 WHERE product_id = 103;
UPDATE inventory SET on_hand = on_hand - 1 WHERE product_id = 105;
COMMIT;
