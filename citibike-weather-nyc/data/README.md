# data/

`citibike_weather_daily.csv` belongs here — the exported result of
`queries/build_dataset.sql`, run in the BigQuery console.

This repo ships without that file pre-populated because the query has to
be executed against live BigQuery public datasets (I don't have a
BigQuery connection from this environment to run it and pull results).

## How to generate it

1. Open [BigQuery console](https://console.cloud.google.com/bigquery).
2. Paste in `queries/build_dataset.sql` and run it.
3. Click **Save Results → CSV (local file)**.
4. Rename the download to `citibike_weather_daily.csv` and place it here,
   replacing this README (or alongside it).

Expected shape: 365 rows (one per day of 2018), 7 columns —
`ride_date, total_trips, avg_trip_duration_sec, avg_temp_f, max_temp_f,
min_temp_f, precip_in`.
