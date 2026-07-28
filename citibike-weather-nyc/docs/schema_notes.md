# Schema Reference Notes

Notes taken while previewing both datasets in Step 2, before writing any
aggregation logic. This is the "read before you query" step — the two
datasets store dates in incompatible formats, and catching that early saves
a lot of debugging later.

## 1. Ride data — `bigquery-public-data.new_york_citibike.citibike_trips`

| Column | Type | Notes |
|---|---|---|
| `tripduration` | INTEGER | seconds |
| `starttime` | TIMESTAMP | full datetime of trip start — this is what we aggregate on |
| `stoptime` | TIMESTAMP | full datetime of trip end |
| `start_station_id` / `start_station_name` | INTEGER / STRING | |
| `end_station_id` / `end_station_name` | INTEGER / STRING | |
| `bikeid` | INTEGER | |
| `usertype` | STRING | `Subscriber` or `Customer` |
| `birth_year` | INTEGER | nullable |
| `gender` | INTEGER | 0 = unknown, 1 = male, 2 = female |

**Key fact:** dates live inside a `TIMESTAMP` column (`starttime`). To group
trips by day we need `DATE(starttime)`, not a string comparison.

**Scale:** 50M+ rows — this dataset must always be queried with `LIMIT`
while exploring, and aggregation must happen in BigQuery (`GROUP BY`), never
by pulling raw rows locally.

## 2. Weather data — `bigquery-public-data.noaa_gsod.gsod<YEAR>`

The GSOD (Global Surface Summary of the Day) dataset is split into **one
table per year** (`gsod1929` ... `gsod2024`, etc.), not one big table. To
pull multiple years in a single query you need a **wildcard table** —
`` `bigquery-public-data.noaa_gsod.gsod*` `` — filtered with
`_TABLE_SUFFIX`.

| Column | Type | Notes |
|---|---|---|
| `stn` | STRING | USAF station id |
| `wban` | STRING | WBAN station id |
| `year` | STRING | e.g. `'2018'` |
| `mo` | STRING | e.g. `'07'` |
| `da` | STRING | e.g. `'04'` |
| `temp` | FLOAT | mean temp, °F |
| `max` / `min` | FLOAT | daily max/min temp, °F |
| `prcp` | FLOAT | precipitation, inches |
| `wdsp` | STRING | mean wind speed |
| `_TABLE_SUFFIX` | — | the year, when querying the wildcard table |

**Key fact:** there is no single date column — `year`, `mo`, and `da` are
separate **strings**. To get a joinable `DATE`, concatenate them and parse
with `PARSE_DATE('%Y%m%d', year || mo || da)`.

## 3. Station reference — `bigquery-public-data.noaa_gsod.stations`

| Column | Type | Notes |
|---|---|---|
| `usaf` | STRING | joins to `gsod.stn` |
| `wban` | STRING | joins to `gsod.wban` |
| `name` | STRING | station name, e.g. contains `'CENTRAL PARK'` |
| `country` | STRING | filter to `'US'` |
| `state` | STRING | filter to `'NY'` |
| `lat` / `lon` | FLOAT | |

Used once, in Step 5, with a `LIKE` search to find the right NYC station id
(Central Park) — then that station's `usaf`/`wban` pair is hardcoded into
the weather query, since it doesn't change.

## Grain mismatch to solve

| | Ride data | Weather data |
|---|---|---|
| Native grain | 1 row per trip (50M+ rows) | 1 row per station-day |
| Date type | `TIMESTAMP` | 3 STRING columns |
| Target join key | `DATE(starttime)` | `PARSE_DATE('%Y%m%d', year||mo||da)` |

The final dataset must collapse ride data to 1 row/day *before* joining —
joining raw trips to daily weather would fan out the weather row 50M+ times.
