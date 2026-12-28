-- Monthly recurring revenue on the first day of each month
SELECT m::date AS month,
       COUNT(s.subscription_id)        AS active_subs,
       COALESCE(SUM(p.monthly_fee), 0) AS mrr
FROM generate_series(DATE '2026-01-01', DATE '2026-12-01', INTERVAL '1 month') AS m
LEFT JOIN dm.subscriptions s ON s.active_during @> m::date
LEFT JOIN dm.plans p         ON p.plan_id = s.plan_id
GROUP BY m ORDER BY m;
