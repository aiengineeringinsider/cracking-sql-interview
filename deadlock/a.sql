\set VERBOSITY default
BEGIN;
UPDATE inventory SET on_hand = on_hand - 1 WHERE product_id = 103;
SELECT pg_sleep(1);
UPDATE inventory SET on_hand = on_hand - 1 WHERE product_id = 105;
COMMIT;
