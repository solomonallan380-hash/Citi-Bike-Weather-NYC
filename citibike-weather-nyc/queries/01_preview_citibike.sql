-- Step: Preview the ride data
-- Goal: look at raw trip records WITHOUT scanning/processing all 50M+ rows.
-- LIMIT keeps this preview cheap and fast even though the table is huge.

SELECT
  tripduration,
  starttime,
  stoptime,
  start_station_name,
  end_station_name,
  usertype
FROM
  `bigquery-public-data.new_york_citibike.citibike_trips`
LIMIT 20;
