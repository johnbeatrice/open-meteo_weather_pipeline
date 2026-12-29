-- read from json file in bronze
-- write to parquet file in staging (overwrite, or create a file if it does not exist)
-- pick the current days file based on the date/time in the filename

-- (sort out some kind of testing/confirmation that the current days file was delivered?)

-- filepath i am querying is: warehouse/bronze/weather_data/year=2026/month=11/day=11/hour=00/weather_la_to_chi_20261111_003520.json
-- s3://warehouse/bronze/weather_data/year=2026/month=11/day=11/hour=00/weather_la_to_chi_20261111_003520.json

-- the same target parquet file will be overwritten every time so that it is idempotent



-- define the target file/location here in the config block. In this case the staging table is materialized as 
-- an in-memory table, because a view is less efficient (re-parsing json for each downstream model)
-- and materialized='external' would write to parquet (which isn't necessary in this case) and that would mean the data
-- would be written to storage before the dbt validation tests ran
{{ config(
    materialized='table',
    location="s3://warehouse/staging/weather_data/weather_la_to_chi_latest.parquet",
    format='parquet'
) }}

with source as (
    -- this select uses the source name, then the table name, from sources.yml
    select * from {{ source('open_meteo', 'daily_forecast') }}
),

flattened as (
    select
        -- Top-level location metadata (cast to explicit types)
        cast(latitude as double) as latitude,
        cast(longitude as double) as longitude,
        cast(elevation as double) as elevation_m,
        cast(timezone as varchar) as timezone,

        -- Zip parallel hourly arrays into individual rows
        cast(unnest(hourly.time) as timestamp) as forecast_timestamp_utc,
        cast(unnest(hourly.temperature_2m) as double) as temperature_2m_c,
        cast(unnest(hourly.precipitation) as double) as precipitation_mm,
        cast(unnest(hourly.snowfall) as double) as snowfall_cm,
        cast(unnest(hourly.snow_depth) as double) as snow_depth_m,
        cast(unnest(hourly.weather_code) as integer) as weather_code,
        cast(unnest(hourly.visibility) as double) as visibility_m,
        cast(unnest(hourly.dew_point_2m) as double) as dew_point_2m_c,
        cast(unnest(hourly.relative_humidity_2m) as integer) as relative_humidity_2m_pct,
        cast(unnest(hourly.wind_speed_10m) as double) as wind_speed_10m_kmh,
        cast(unnest(hourly.wind_gusts_10m) as double) as wind_gusts_10m_kmh,
        cast(unnest(hourly.wind_direction_10m) as integer) as wind_direction_10m_deg

    from source
)


select 
 -- primary key
    {{ dbt_utils.generate_surrogate_key(['latitude', 'longitude', 'forecast_timestamp_utc']) }} AS weather_forecast_pk,
    *,
    -- Audit timestamp (records when this dbt run wrote the batch)
    cast('{{ run_started_at }}' as timestamptz) as dbt_updated_at_utc 
FROM flattened
