

with staging as (
    select * from "memory"."main"."stg_hourly_weather"
)

select
    -- Primary Key
    weather_forecast_pk as hourly_weather_observation_id,

    -- Foreign Keys
    md5(cast(coalesce(cast(latitude as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(longitude as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as weather_location_id,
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
    cast('2026-12-28 18:47:16.578540+00:00' as timestamptz) as dbt_updated_at_utc

from staging