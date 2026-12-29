

select
    cast(wmo_code as integer) as wmo_code,
    cast(description as varchar) as description,
    -- Audit timestamp (records when this dbt run wrote the batch)
    cast('2026-12-28 18:47:16.578540+00:00' as timestamptz) as dbt_updated_at_utc
from "memory"."main"."wmo_weather_codes"