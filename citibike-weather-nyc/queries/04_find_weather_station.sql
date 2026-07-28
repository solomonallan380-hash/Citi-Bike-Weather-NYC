-- Step: Find the right NYC weather station
-- Goal: search the station reference table with LIKE instead of guessing
-- a station id. We want a Manhattan station (Central Park) so it's
-- geographically representative of the Citi Bike service area.

SELECT
  usaf,
  wban,
  name,
  state,
  country,
  lat,
  lon
FROM
  `bigquery-public-data.noaa_gsod.stations`
WHERE
  name LIKE '%CENTRAL PARK%'
  AND country = 'US'
  AND state = 'NY';

-- Expected result: NY CITY CENTRAL PARK, usaf = 725060, wban = 94728.
-- Record whichever usaf/wban pair your query returns — it gets hardcoded
-- into the weather query in the next step since the station doesn't change.
