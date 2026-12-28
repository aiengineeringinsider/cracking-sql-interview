SELECT calls,
       round(total_exec_time::numeric, 1)  AS total_ms,
       round(mean_exec_time::numeric, 3)   AS mean_ms,
       rows,
       left(regexp_replace(query, '\s+', ' ', 'g'), 42) AS query
FROM pg_stat_statements
WHERE dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
  AND query ILIKE '%big_orders%'
ORDER BY total_exec_time DESC
LIMIT 4;
