-- merge overlapping or touching outage intervals, then total downtime
WITH flagged AS (
  SELECT service, started_at, ended_at,
         CASE WHEN started_at <= MAX(ended_at) OVER (
                    PARTITION BY service ORDER BY started_at, ended_at
                    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)
              THEN 0 ELSE 1 END AS starts_new
  FROM lab.outages
), numbered AS (
  SELECT *, SUM(starts_new) OVER (PARTITION BY service ORDER BY started_at, ended_at
                                  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS grp
  FROM flagged
), merged AS (
  SELECT service, MIN(started_at) AS started_at, MAX(ended_at) AS ended_at
  FROM numbered GROUP BY service, grp
)
SELECT service, started_at, ended_at, ended_at - started_at AS duration
FROM merged ORDER BY service, started_at;
