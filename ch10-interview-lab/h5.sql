-- activity in the 30 days before each label date: leaky vs point-in-time
SELECT l.user_id, l.label_date, l.churned,
       COUNT(a.activity_date) FILTER (WHERE a.activity_date >= l.label_date - 30)  AS leaky_30d,
       COUNT(a.activity_date) FILTER (WHERE a.activity_date >= l.label_date - 30
                                        AND a.activity_date <  l.label_date)      AS safe_30d
FROM lab.labels l
LEFT JOIN lab.activity a ON a.user_id = l.user_id
GROUP BY l.user_id, l.label_date, l.churned
ORDER BY l.label_date, l.user_id;
