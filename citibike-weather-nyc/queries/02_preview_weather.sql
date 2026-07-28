-- Step: Preview the weather data
-- Goal: see how one year of GSOD daily weather is shaped before dealing
-- with the wildcard/multi-year version of the table.
-- Note: year/mo/da are separate STRING columns, not a DATE.

SELECT
  stn,
  wban,
  year,
  mo,
  da,
  temp,
  max,
  min,
  prcp
FROM
  `bigquery-public-data.noaa_gsod.gsod2018`
LIMIT 20;
