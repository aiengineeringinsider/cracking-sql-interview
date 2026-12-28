CREATE TABLE b2 AS SELECT * FROM big_orders;
ALTER TABLE b2 SET (autovacuum_enabled=false);
UPDATE b2 SET amount=amount+1;
UPDATE b2 SET amount=amount-1;
VACUUM b2;
SELECT pg_size_pretty(pg_table_size('b2')) s1;
UPDATE b2 SET amount = amount + 1;
SELECT pg_size_pretty(pg_table_size('b2')) AS size_after_third_update;
DROP TABLE b2;
