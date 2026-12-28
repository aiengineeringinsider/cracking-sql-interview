WITH eligible AS (
  SELECT t.user_id, t.channel,
         ROW_NUMBER() OVER (PARTITION BY t.user_id ORDER BY t.touched_at)      AS first_rank,
         ROW_NUMBER() OVER (PARTITION BY t.user_id ORDER BY t.touched_at DESC) AS last_rank,
         COUNT(*)     OVER (PARTITION BY t.user_id)                            AS touches
  FROM lab.touches t
  JOIN lab.signups s ON s.user_id = t.user_id
  WHERE t.touched_at < s.signed_up_at          -- a touch after signup earned nothing
)
SELECT channel,
       COUNT(*) FILTER (WHERE first_rank = 1)  AS first_touch,
       COUNT(*) FILTER (WHERE last_rank  = 1)  AS last_touch,
       ROUND(SUM(1.0 / touches), 2)            AS linear
FROM eligible
GROUP BY channel
ORDER BY channel;
