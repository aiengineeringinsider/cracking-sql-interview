SELECT a.pid,
       pg_blocking_pids(a.pid)            AS blocked_by,
       a.wait_event_type                  AS waiting_on,
       round(EXTRACT(EPOCH FROM now() - a.query_start)::numeric, 1) AS secs,
       left(a.query, 34)                  AS query
FROM pg_stat_activity a
WHERE a.datname = current_database()
  AND a.pid <> pg_backend_pid()
  AND a.backend_type = 'client backend'
ORDER BY a.query_start;
