{{ config(
    materialized='external',
    location="s3://warehouse/gold/weather_data/daily_location_weather.parquet",
    format='parquet'
) }}

with observations as (
    select * from {{ ref('hourly_weather_observations') }}
),

locations as (
    select * from {{ ref('weather_locations') }}
),

codes as (
    select * from {{ ref('weather_codes') }}
),

enriched as (
    select
        -- Primary & Foreign Keys
        o.hourly_weather_observation_id,
        o.weather_location_id,

        -- Timestamps & Time Buckets
        o.time_utc,
        cast(o.time_utc as date) as observation_date_utc,
        extract('hour' from o.time_utc) as hour_of_day_utc,
        case
            when extract('hour' from o.time_utc) between 0 and 5 then 'Night'
            when extract('hour' from o.time_utc) between 6 and 11 then 'Morning'
            when extract('hour' from o.time_utc) between 12 and 17 then 'Afternoon'
            else 'Evening'
        end as time_of_day,

        -- Location Attributes (from Silver weather_locations)
        l.latitude,
        l.longitude,
        l.timezone,
        l.elevation_m,
        round(l.elevation_m * 3.28084, 0) as elevation_ft,

        -- Weather Condition (from Silver weather_codes)
        o.weather_code,
        coalesce(c.description, 'Unknown') as weather_description,

        -- Metric Measurements (from Silver hourly_weather_observations)
        o.temperature_2m_c,
        o.dew_point_2m_c,
        round(o.temperature_2m_c - o.dew_point_2m_c, 2) as dew_point_spread_c,
        o.precipitation_mm,
        o.snowfall_cm,
        o.snow_depth_m,
        o.visibility_m,
        o.relative_humidity_2m_pct,
        o.wind_speed_10m_kmh,
        o.wind_gusts_10m_kmh,
        o.wind_direction_10m_deg,

        -- US Imperial Unit Conversions
        round((o.temperature_2m_c * 9.0 / 5.0) + 32.0, 1) as temperature_2m_f,
        round((o.dew_point_2m_c * 9.0 / 5.0) + 32.0, 1) as dew_point_2m_f,
        round(o.precipitation_mm / 25.4, 2) as precipitation_in,
        round(o.snowfall_cm / 2.54, 2) as snowfall_in,
        round(o.snow_depth_m * 39.3701, 1) as snow_depth_in,
        round(o.visibility_m / 1609.34, 2) as visibility_miles,
        round(o.wind_speed_10m_kmh * 0.621371, 1) as wind_speed_10m_mph,
        round(o.wind_gusts_10m_kmh * 0.621371, 1) as wind_gusts_10m_mph,

        -- Weighted Hazard Risk Score (10 pts = Severe threshold, 5 pts = Caution threshold)
        (
            -- Visibility points
            case
                when o.visibility_m < 250.0 then 10
                when o.visibility_m < 500.0 then 5
                else 0
            end
            -- Wind gust points
            + case
                when o.wind_gusts_10m_kmh > 80.0 then 10
                when o.wind_gusts_10m_kmh > 60.0 then 5
                else 0
            end
            -- Snowfall points
            + case
                when o.snowfall_cm >= 2.5 then 10
                when o.snowfall_cm > 0.0 then 5
                else 0
            end
            -- Freezing rain / ice points
            + case
                when o.temperature_2m_c <= 0.0 and o.precipitation_mm > 0.0 then 10
                when o.temperature_2m_c <= 0.0 and o.snow_depth_m >= 0.05 then 5
                else 0
            end
        ) as hazard_risk_score

    from observations o
    left join locations l
        on o.weather_location_id = l.weather_location_id
    left join codes c
        on o.weather_code = c.wmo_code
)

select
    *,
    (hazard_risk_score >= 5) as is_hazardous_driving,
    case
        when hazard_risk_score >= 10 then 'Severe'
        when hazard_risk_score >= 5 then 'Caution'
        else 'Normal'
    end as driving_hazard_severity,

    -- Audit timestamp (records when this dbt run wrote the batch)
    cast('{{ run_started_at }}' as timestamptz) as dbt_updated_at_utc
    
from enriched
