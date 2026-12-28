WITH split AS (
  SELECT *, CASE WHEN label_date < DATE '2026-07-01' THEN 'train' ELSE 'test' END AS part
  FROM lab.labels
)
SELECT part, COUNT(*) AS rows, MIN(label_date) AS first_label, MAX(label_date) AS last_label,
       COUNT(*) FILTER (WHERE churned) AS churned,
       COUNT(*) FILTER (WHERE part = 'test' AND user_id IN
             (SELECT user_id FROM split WHERE part = 'train')) AS users_seen_in_train
FROM split
GROUP BY part
ORDER BY first_label;
