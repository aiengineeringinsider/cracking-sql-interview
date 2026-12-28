-- E1
SELECT o.order_id, o.status
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = o.order_id);
-- E2
SELECT relname, n_live_tup, n_dead_tup,
       round(100.0 * n_dead_tup / NULLIF(n_live_tup, 0), 1) AS dead_pct
FROM pg_stat_user_tables
WHERE n_dead_tup > 0.2 * n_live_tup AND n_dead_tup > 0
ORDER BY dead_pct DESC;
-- E3
\set VERBOSITY terse
CREATE ROLE support NOLOGIN;
CREATE VIEW smb_contacts WITH (security_barrier) AS
  SELECT customer_id, first_name, last_name, email
  FROM customers WHERE segment = 'smb';
GRANT SELECT ON smb_contacts TO support;
SET ROLE support;
SELECT * FROM smb_contacts ORDER BY customer_id;
SELECT COUNT(*) FROM customers;
RESET ROLE;
