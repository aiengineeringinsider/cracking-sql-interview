\timing on
BEGIN;
SELECT product_id FROM inventory
WHERE product_id IN (103, 105) ORDER BY product_id FOR UPDATE;
UPDATE inventory SET on_hand = on_hand - 2 WHERE product_id = 105;
UPDATE inventory SET on_hand = on_hand - 2 WHERE product_id = 103;
COMMIT;
