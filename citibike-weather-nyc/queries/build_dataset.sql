-- =============================================================
-- build_dataset.sql
-- Hudson Mobility Analytics — Citi Bike x Weather modeling dataset
--
-- Produces one row per calendar day (2018) with:
--   - total trips and average trip duration that day (Citi Bike)
--   - mean/max/min temperature and precipitation that day (NOAA GSOD,
--     Central Park station)
--
-- Uses:
--   - WITH (CTEs) to name each building block
--   - DATE() to convert the ride TIMESTAMP into a date key
--   - Wildcard table + _TABLE_SUFFIX to scan multiple yearly weather tables
--   - PARSE_DATE() to build a date key out of weather's year/mo/da strings
--   - INNER JOIN on the shared date key
-- =============================================================

WITH daily_rides AS (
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
),

daily_weather AS (
  SELECT
    PARSE_DATE('%Y%m%d', CONCAT(year, mo, da)) AS weather_date,
    temp AS avg_temp_f,
    max AS max_temp_f,
    min AS min_temp_f,
    prcp AS precip_in
  FROM
    `bigquery-public-data.noaa_gsod.gsod*`
  WHERE
    stn = '725060'                       -- Central Park station (Step 4)
    AND wban = '94728'
    AND _TABLE_SUFFIX BETWEEN '2018' AND '2018'
)

SELECT
  r.ride_date,
  r.total_trips,
  r.avg_trip_duration_sec,
  w.avg_temp_f,
  w.max_temp_f,
  w.min_temp_f,
  w.precip_in
FROM
  daily_rides AS r
INNER JOIN
  daily_weather AS w
  ON r.ride_date = w.weather_date
ORDER BY
  r.ride_date;

-- To export: BigQuery console → run this query → "Save Results" →
-- CSV (local file), or "Export" → CSV to GCS if the result set is large.
-- Save the file as data/citibike_weather_daily.csv in this repo.
