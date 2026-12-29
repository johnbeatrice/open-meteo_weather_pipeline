{{ config(
    materialized='external',
    location="s3://warehouse/silver/weather_data/hourly_weather_observations.parquet",
    format='parquet'
) }}

with staging as (
    select * from {{ ref('stg_hourly_weather') }}
)

select
    -- Primary Key
    weather_forecast_pk as hourly_weather_observation_id,

    -- Foreign Keys
    {{ dbt_utils.generate_surrogate_key(['latitude', 'longitude']) }} as weather_location_id,
    weather_code,

    -- Observation Timestamp & Metrics
    forecast_timestamp_utc as time_utc,
    temperature_2m_c,
    precipitation_mm,
    snowfall_cm,
    snow_depth_m,
    visibility_m,
    dew_point_2m_c,
    relative_humidity_2m_pct,
    wind_speed_10m_kmh,
    wind_gusts_10m_kmh,
    wind_direction_10m_deg,
    -- Audit timestamp (records when this dbt run wrote the batch)
    cast('{{ run_started_at }}' as timestamptz) as dbt_updated_at_utc

from staging
