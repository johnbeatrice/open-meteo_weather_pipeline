{{ config(
    materialized='external',
    location="s3://warehouse/silver/weather_data/weather_locations.parquet",
    format='parquet'
) }}

with staging as (
    select
        latitude,
        longitude,
        timezone,
        elevation_m
    from {{ ref('stg_hourly_weather') }}
),

deduplicated as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['latitude', 'longitude']) }} as weather_location_id,
        latitude,
        longitude,
        timezone,
        elevation_m
    from staging
)

select 
    *,
    -- Audit timestamp (records when this dbt run wrote the batch)
    cast('{{ run_started_at }}' as timestamptz) as dbt_updated_at_utc 
from deduplicated
