-- longest streak when one missed day does not break it (gap of at most 2 days)
WITH ordered AS (
  SELECT user_id, login_date,
         login_date - LAG(login_date) OVER (PARTITION BY user_id ORDER BY login_date) AS gap
  FROM lab.logins
), grouped AS (
  SELECT user_id, login_date,
         SUM(CASE WHEN gap IS NULL OR gap > 2 THEN 1 ELSE 0 END)
           OVER (PARTITION BY user_id ORDER BY login_date
                 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS streak_id
  FROM ordered
), streaks AS (
  SELECT user_id, streak_id, MIN(login_date) AS start_day, MAX(login_date) AS end_day,
         COUNT(*) AS login_days
  FROM grouped GROUP BY user_id, streak_id
)
SELECT DISTINCT ON (user_id) user_id, start_day, end_day, login_days,
       end_day - start_day + 1 AS span_days
FROM streaks
ORDER BY user_id, span_days DESC, start_day;
