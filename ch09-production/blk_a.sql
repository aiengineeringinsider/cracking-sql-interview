BEGIN;
UPDATE inventory SET on_hand = on_hand - 1 WHERE product_id = 103;
SELECT pg_sleep(4);
COMMIT;
