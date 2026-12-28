SELECT setseed(0.42);
CREATE TABLE big_orders AS
SELECT g AS order_id,
       1 + floor(random() * 12)::int AS customer_id,
       date_trunc('minute', TIMESTAMP '2024-01-01'
         + random() * INTERVAL '1095 days') AS order_date,
       CASE WHEN r < 0.70 THEN 'delivered' WHEN r < 0.85 THEN 'shipped'
            WHEN r < 0.91 THEN 'returned' WHEN r < 0.98 THEN 'cancelled'
            ELSE 'pending' END AS status,
       (ARRAY['web','app','store'])[1 + floor(random() * 3)::int] AS channel,
       round((20 + random() * 1980)::numeric, 2) AS amount
FROM (SELECT g, random() AS r FROM generate_series(1, 200000) AS g) s;
ALTER TABLE big_orders ADD PRIMARY KEY (order_id);
VACUUM ANALYZE big_orders;

SET max_parallel_workers_per_gather = 0;
\echo ===== w3
SELECT r.rider_id, r.rider_name, r.home_city
FROM lab.riders r
WHERE NOT EXISTS (SELECT 1 FROM lab.trips t
                  WHERE t.rider_id = r.rider_id AND t.status = 'completed')
ORDER BY r.rider_id;

\echo ===== w4
SELECT EXTRACT(HOUR FROM requested_at)::int AS hour_of_day, COUNT(*) AS requests
FROM lab.trips
GROUP BY 1
ORDER BY requests DESC
FETCH FIRST 1 ROWS WITH TIES;

\echo ===== a6
SELECT a.room_no, a.guest AS guest_a, b.guest AS guest_b,
       GREATEST(a.check_in, b.check_in)   AS overlap_from,
       LEAST(a.check_out, b.check_out)    AS overlap_to
FROM lab.bookings a
JOIN lab.bookings b
  ON  b.room_no    = a.room_no
  AND b.booking_id > a.booking_id          -- each pair once, never itself
  AND a.check_in   < b.check_out
  AND b.check_in   < a.check_out
ORDER BY a.room_no, a.booking_id;

\echo ===== f6
WITH first_seen AS (
  SELECT user_id, MIN(login_date) AS first_day FROM lab.logins GROUP BY user_id
)
SELECT d.login_date,
       COUNT(DISTINCT d.user_id)                       AS daily_users,
       COUNT(DISTINCT f.user_id)                       AS new_users,
       SUM(COUNT(DISTINCT f.user_id))
         OVER (ORDER BY d.login_date)                  AS cumulative_users
FROM lab.logins d
LEFT JOIN first_seen f ON f.user_id = d.user_id AND f.first_day = d.login_date
GROUP BY d.login_date
ORDER BY d.login_date;

\echo ===== f7
WITH ordered AS (
  SELECT user_id, login_date,
         login_date - LAG(login_date)
           OVER (PARTITION BY user_id ORDER BY login_date) AS gap
  FROM lab.logins
), grouped AS (
  SELECT user_id, login_date,
         SUM(CASE WHEN gap IS NULL OR gap > 2 THEN 1 ELSE 0 END)
           OVER (PARTITION BY user_id ORDER BY login_date
                 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS streak_id
  FROM ordered
), streaks AS (
  SELECT user_id, streak_id, MIN(login_date) AS start_day,
         MAX(login_date) AS end_day, COUNT(*) AS login_days
  FROM grouped GROUP BY user_id, streak_id
)
SELECT DISTINCT ON (user_id) user_id, start_day, end_day, login_days,
       end_day - start_day + 1 AS span_days
FROM streaks
ORDER BY user_id, span_days DESC, start_day;

\echo ===== f8
WITH flagged AS (
  SELECT service, started_at, ended_at,
         CASE WHEN started_at <= MAX(ended_at) OVER (
                    PARTITION BY service ORDER BY started_at, ended_at
                    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)
              THEN 0 ELSE 1 END AS starts_new
  FROM lab.outages
), numbered AS (
  SELECT *, SUM(starts_new) OVER (
              PARTITION BY service ORDER BY started_at, ended_at
              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS grp
  FROM flagged
), merged AS (
  SELECT service, MIN(started_at) AS started_at, MAX(ended_at) AS ended_at
  FROM numbered GROUP BY service, grp
)
SELECT service, started_at, ended_at, ended_at - started_at AS duration
FROM merged ORDER BY service, started_at;

\echo ===== h1
WITH ranked AS (
  SELECT city, fare,
         ROW_NUMBER() OVER (PARTITION BY city ORDER BY fare) AS rn,
         COUNT(*)     OVER (PARTITION BY city)               AS n
  FROM lab.trips
  WHERE status = 'completed'
)
SELECT city, n AS trips, AVG(fare)::numeric(6,2) AS median_fare
FROM ranked
WHERE rn IN ((n + 1) / 2, (n + 2) / 2)   -- one middle row if n is odd, two if even
GROUP BY city, n
ORDER BY city;

\echo ===== h2
WITH eligible AS (
  SELECT t.user_id, t.channel,
         ROW_NUMBER() OVER (PARTITION BY t.user_id
                            ORDER BY t.touched_at)      AS first_rank,
         ROW_NUMBER() OVER (PARTITION BY t.user_id
                            ORDER BY t.touched_at DESC) AS last_rank,
         COUNT(*)     OVER (PARTITION BY t.user_id)     AS touches
  FROM lab.touches t
  JOIN lab.signups s ON s.user_id = t.user_id
  WHERE t.touched_at < s.signed_up_at      -- a touch after signup earned nothing
)
SELECT channel,
       COUNT(*) FILTER (WHERE first_rank = 1)  AS first_touch,
       COUNT(*) FILTER (WHERE last_rank  = 1)  AS last_touch,
       ROUND(SUM(1.0 / touches), 2)            AS linear
FROM eligible
GROUP BY channel
ORDER BY channel;

\echo ===== bom
WITH RECURSIVE explode AS (
  SELECT child_part AS part, qty AS total_qty
  FROM lab.bom WHERE parent_part = 'bike'
  UNION ALL
  SELECT b.child_part, e.total_qty * b.qty        -- multiply down the path
  FROM explode e
  JOIN lab.bom b ON b.parent_part = e.part
)
SELECT e.part, SUM(e.total_qty) AS qty_per_bike, c.unit_cost,
       SUM(e.total_qty) * c.unit_cost AS cost,
       SUM(SUM(e.total_qty) * c.unit_cost) OVER () AS bike_cost
FROM explode e
JOIN lab.part_cost c ON c.part = e.part      -- every part we buy, at any level
GROUP BY e.part, c.unit_cost
ORDER BY cost DESC;

\echo ===== h4
WITH normalized AS (
  SELECT example_id, prompt, expected, added_at,
         trim(regexp_replace(lower(prompt), '[^a-z0-9]+', ' ', 'g')) AS prompt_key
  FROM lab.eval_examples
), ranked AS (
  SELECT *,
         ROW_NUMBER() OVER (PARTITION BY prompt_key
                            ORDER BY added_at, example_id) AS rn,
         DENSE_RANK() OVER (PARTITION BY prompt_key ORDER BY expected)
       + DENSE_RANK() OVER (PARTITION BY prompt_key ORDER BY expected DESC)
       - 1 AS answers
  FROM normalized
)
SELECT example_id, prompt_key, expected, rn = 1 AS keep, answers
FROM ranked
ORDER BY prompt_key, rn;

\echo ===== h5
SELECT l.user_id, l.label_date, l.churned,
       COUNT(a.activity_date)
         FILTER (WHERE a.activity_date >= l.label_date - 30) AS leaky_30d,
       COUNT(a.activity_date)
         FILTER (WHERE a.activity_date >= l.label_date - 30
                   AND a.activity_date <  l.label_date)   AS safe_30d
FROM lab.labels l
LEFT JOIN lab.activity a ON a.user_id = l.user_id
GROUP BY l.user_id, l.label_date, l.churned
ORDER BY l.label_date, l.user_id;

\echo ===== h5
WITH split AS (
  SELECT *, CASE WHEN label_date < DATE '2026-07-01'
                 THEN 'train' ELSE 'test' END AS part
  FROM lab.labels
)
SELECT part, COUNT(*) AS rows,
       MIN(label_date) AS first_label, MAX(label_date) AS last_label,
       COUNT(*) FILTER (WHERE churned) AS churned,
       COUNT(*) FILTER (WHERE part = 'test' AND user_id IN
             (SELECT user_id FROM split WHERE part = 'train'))
         AS users_seen_in_train
FROM split
GROUP BY part
ORDER BY first_label;

\echo ===== d1
CREATE TABLE lab.reviews (
    review_id  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id   int      NOT NULL,
    line_no    int      NOT NULL,
    rating     smallint NOT NULL CHECK (rating BETWEEN 1 AND 5),
    body       text     CHECK (length(body) <= 2000),
    created_at timestamptz NOT NULL DEFAULT now(),
    FOREIGN KEY (order_id, line_no) REFERENCES order_items (order_id, line_no),
    UNIQUE (order_id, line_no)           -- one review per purchased line
);
INSERT INTO lab.reviews (order_id, line_no, rating, body)
     VALUES (1001, 1, 5, 'Great screen');
INSERT INTO lab.reviews (order_id, line_no, rating) VALUES (1001, 1, 4);
INSERT INTO lab.reviews (order_id, line_no, rating) VALUES (1001, 9, 4);
INSERT INTO lab.reviews (order_id, line_no, rating) VALUES (1002, 1, 6);

\echo ===== d2
EXPLAIN (ANALYZE, COSTS OFF)
SELECT order_id, customer_id, order_date, amount
FROM big_orders
WHERE channel = 'app' AND status = 'pending'
ORDER BY order_date DESC
LIMIT 20;

\echo ===== d2
CREATE INDEX big_orders_ch_st_date
    ON big_orders (channel, status, order_date DESC);
ANALYZE big_orders;
-- the same EXPLAIN again
