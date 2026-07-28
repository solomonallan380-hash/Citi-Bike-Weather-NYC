-- Step: Aggregate raw trips up to one row per day
-- Goal: collapse 50M+ individual trip records down to a daily ridership
-- count. DATE() converts the starttime TIMESTAMP into a joinable date.
-- Scoped to 2018 to keep the assignment's runtime/cost reasonable and to
-- match the weather station range used later — widen the WHERE clause if
-- your assignment wants a different year range.

SELECT
  DATE(starttime) AS ride_date,
  COUNT(*) AS total_trips,
  ROUND(AVG(tripduration), 1) AS avg_trip_duration_sec
FROM
  `bigquery-public-data.new_york_citibike.citibike_trips`
WHERE
  starttime BETWEEN '2018-01-01' AND '2018-12-31'
GROUP BY
  ride_date
ORDER BY
  ride_date;
