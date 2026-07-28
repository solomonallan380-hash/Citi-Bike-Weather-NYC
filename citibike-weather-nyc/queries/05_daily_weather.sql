-- Step: Pull daily weather for the Central Park station across multiple years
-- Goal: query several yearly GSOD tables at once using a wildcard table +
-- _TABLE_SUFFIX, and build a real DATE out of the year/mo/da strings with
-- PARSE_DATE so it can later be joined to ride_date.

SELECT
  PARSE_DATE('%Y%m%d', CONCAT(year, mo, da)) AS weather_date,
  temp AS avg_temp_f,
  max AS max_temp_f,
  min AS min_temp_f,
  prcp AS precip_in
FROM
  `bigquery-public-data.noaa_gsod.gsod*`
WHERE
  stn = '725060'                     -- Central Park, from Step 4
  AND wban = '94728'
  AND _TABLE_SUFFIX BETWEEN '2018' AND '2018'
ORDER BY
  weather_date;
