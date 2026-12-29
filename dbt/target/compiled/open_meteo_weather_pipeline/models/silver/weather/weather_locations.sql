

with staging as (
    select
        latitude,
        longitude,
        timezone,
        elevation_m
    from "memory"."main"."stg_hourly_weather"
),

deduplicated as (
    select distinct
        md5(cast(coalesce(cast(latitude as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(longitude as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as weather_location_id,
        latitude,
        longitude,
        timezone,
        elevation_m
    from staging
)

select 
    *,
    -- Audit timestamp (records when this dbt run wrote the batch)
    cast('2026-12-28 18:47:16.578540+00:00' as timestamptz) as dbt_updated_at_utc 
from deduplicated