-- Q: riders with no completed trip
SELECT r.rider_id, r.rider_name, r.home_city
FROM lab.riders r
WHERE NOT EXISTS (SELECT 1 FROM lab.trips t
                  WHERE t.rider_id = r.rider_id AND t.status = 'completed')
ORDER BY r.rider_id;
-- Q: busiest request hours with ties
SELECT EXTRACT(HOUR FROM requested_at)::int AS hour_of_day, COUNT(*) AS requests
FROM lab.trips
GROUP BY 1
ORDER BY requests DESC
FETCH FIRST 1 ROWS WITH TIES;
SELECT EXTRACT(HOUR FROM requested_at)::int AS hour_of_day, COUNT(*) AS requests
FROM lab.trips GROUP BY 1 ORDER BY 1;
