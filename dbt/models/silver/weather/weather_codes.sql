{{ config(
    materialized='external',
    location="s3://warehouse/silver/weather_data/weather_codes.parquet",
    format='parquet'
) }}

select
    cast(wmo_code as integer) as wmo_code,
    cast(description as varchar) as description,
    -- Audit timestamp (records when this dbt run wrote the batch)
    cast('{{ run_started_at }}' as timestamptz) as dbt_updated_at_utc
from {{ ref('wmo_weather_codes') }}
