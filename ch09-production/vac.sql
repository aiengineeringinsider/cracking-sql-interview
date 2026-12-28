CREATE TABLE bloat_demo AS SELECT * FROM big_orders;
ALTER TABLE bloat_demo SET (autovacuum_enabled = false);   -- so we can watch
ANALYZE bloat_demo;
SELECT pg_size_pretty(pg_table_size('bloat_demo')) AS size_before;
UPDATE bloat_demo SET amount = amount + 1;                  -- every row gets a new version
UPDATE bloat_demo SET amount = amount - 1;
SELECT pg_stat_force_next_flush();
SELECT pg_size_pretty(pg_table_size('bloat_demo')) AS size_after_updates,
       n_dead_tup
FROM pg_stat_user_tables WHERE relname = 'bloat_demo';
VACUUM bloat_demo;
SELECT pg_stat_force_next_flush();
SELECT pg_size_pretty(pg_table_size('bloat_demo')) AS size_after_vacuum,
       n_dead_tup
FROM pg_stat_user_tables WHERE relname = 'bloat_demo';
VACUUM FULL bloat_demo;
SELECT pg_size_pretty(pg_table_size('bloat_demo')) AS size_after_vacuum_full;
