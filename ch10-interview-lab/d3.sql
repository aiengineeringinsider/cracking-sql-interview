\timing on
CREATE TABLE mig_demo AS SELECT * FROM big_orders;
SELECT pg_relation_filenode('mig_demo') AS file_before;
ALTER TABLE mig_demo ADD COLUMN currency text NOT NULL DEFAULT 'USD';
SELECT pg_relation_filenode('mig_demo') AS file_after_constant_default;
ALTER TABLE mig_demo ADD COLUMN loaded_at timestamptz NOT NULL DEFAULT clock_timestamp();
SELECT pg_relation_filenode('mig_demo') AS file_after_volatile_default;
DROP TABLE mig_demo;
