-- cumulative distinct users by day
WITH first_seen AS (
  SELECT user_id, MIN(login_date) AS first_day FROM lab.logins GROUP BY user_id
)
SELECT d.login_date,
       COUNT(DISTINCT d.user_id)                       AS daily_users,
       COUNT(DISTINCT f.user_id)                       AS new_users,
       SUM(COUNT(DISTINCT f.user_id)) OVER (ORDER BY d.login_date) AS cumulative_users
FROM lab.logins d
LEFT JOIN first_seen f ON f.user_id = d.user_id AND f.first_day = d.login_date
GROUP BY d.login_date
ORDER BY d.login_date;
