# Citi Bike x Weather — Daily Ridership Modeling Dataset

**Hudson Mobility Analytics** (fictitious consultancy) — SQL project built
for NYC's bike share operations team, who want to understand what drives
daily ridership so they can plan bike availability and staffing.

This repo aggregates 50M+ individual Citi Bike trip records into daily
totals and joins them to matching daily weather observations, producing a
single analysis-ready CSV for downstream modeling (e.g. "does ridership
drop when it rains / when it's under 40°F?").

## Data sources

Both datasets are public and queried directly in BigQuery — nothing is
downloaded in raw form.

| Dataset | Table | Grain |
|---|---|---|
| Citi Bike trips | `bigquery-public-data.new_york_citibike.citibike_trips` | 1 row per trip (50M+ rows) |
| NOAA daily weather (GSOD) | `bigquery-public-data.noaa_gsod.gsod*` (wildcard, one table per year) | 1 row per station-day |
| Weather station lookup | `bigquery-public-data.noaa_gsod.stations` | 1 row per station |

Weather is pulled from the **Central Park station** (USAF `725060` / WBAN
`94728`) as the representative NYC observation point for the Citi Bike
service area.

## Repo structure

```
citibike-weather-nyc/
├── README.md                          ← you are here
├── .gitignore
├── data/
│   ├── README.md                      ← how to (re)generate the CSV
│   └── citibike_weather_daily.csv     ← final joined output (see below)
├── queries/
│   ├── 01_preview_citibike.sql        ← Step 1: preview ride data
│   ├── 02_preview_weather.sql         ← Step 2: preview weather data
│   ├── 03_daily_trip_counts.sql       ← Step 3: aggregate trips to daily
│   ├── 04_find_weather_station.sql    ← Step 4: LIKE search for station
│   ├── 05_daily_weather.sql           ← Step 5: multi-year weather pull
│   └── build_dataset.sql              ← final deliverable: full CTE + join
└── docs/
    └── schema_notes.md                ← schema reference for both datasets
```

## How to run this

1. Open the [BigQuery console](https://console.cloud.google.com/bigquery)
   (or `bq query` via the `gcloud` CLI) — no setup needed beyond a Google
   Cloud project, since these are public datasets.
2. Run the queries in `queries/` in order, 01 → 05, to reproduce each
   intermediate step.
3. Run `queries/build_dataset.sql` for the final joined table.
4. Export the result as CSV and save it to `data/citibike_weather_daily.csv`
   (see `data/README.md` for exact steps).

## Approach

1. **Preview before touching the full table.** `SELECT ... LIMIT 20` on
   both raw tables first, to understand column names/types before writing
   any aggregation — critical here since the two datasets store dates in
   completely incompatible formats (`TIMESTAMP` vs. three separate STRING
   columns).
2. **Aggregate trips to daily grain.** `COUNT(*)` + `GROUP BY DATE(starttime)`
   collapses 50M+ trip rows to 365 rows (one per day of 2018).
3. **Find the right weather station.** `LIKE '%CENTRAL PARK%'` against the
   station reference table instead of guessing a station id.
4. **Pull multi-year weather in one query.** The GSOD dataset splits weather
   by year into separate tables (`gsod2017`, `gsod2018`, ...), so a wildcard
   table (`gsod*`) + `_TABLE_SUFFIX` filter scans the needed years at once.
   `PARSE_DATE('%Y%m%d', year || mo || da)` turns the three string columns
   into a real, joinable `DATE`.
5. **Join on the shared date key.** Two `WITH` CTEs (`daily_rides`,
   `daily_weather`) keep each aggregation step readable, then an
   `INNER JOIN` on the date key produces the final one-row-per-day table.

## Output schema

`data/citibike_weather_daily.csv`

| Column | Type | Description |
|---|---|---|
| `ride_date` | DATE | calendar day |
| `total_trips` | INTEGER | Citi Bike trips started that day |
| `avg_trip_duration_sec` | FLOAT | mean trip duration, seconds |
| `avg_temp_f` | FLOAT | mean temperature, °F |
| `max_temp_f` | FLOAT | max temperature, °F |
| `min_temp_f` | FLOAT | min temperature, °F |
| `precip_in` | FLOAT | precipitation, inches |

## Learning objectives covered

- [x] `SELECT` / `FROM` / `LIMIT` to preview a 50M+ row table cheaply
- [x] `COUNT` + `GROUP BY` to aggregate trips to daily grain
- [x] `DATE()` and `PARSE_DATE()` to reconcile two incompatible date formats
- [x] Wildcard tables + `_TABLE_SUFFIX` to query multiple years of weather at once
- [x] `WITH` (CTEs) to organize a multi-step query into named building blocks
- [x] `INNER JOIN` to combine ridership and weather on a shared date key
- [x] `LIKE` to search a reference table for the correct weather station
- [x] A navigable repo structure: code, data, queries, docs, README, `.gitignore`
