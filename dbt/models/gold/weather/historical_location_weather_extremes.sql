{# this block is commented out ...
{{ config(
    materialized='external',
    location="s3://warehouse/gold/weather_data/historical_location_weather_extremes.parquet",
    format='parquet'
) }}
#}

{{ config(
    materialized='external',
    location="s3://warehouse/gold/weather_data/historical_location_weather_extremes",
    options={
        "format": "parquet",
        "partition_by": "observation_date_utc",
        "overwrite_or_ignore": 1
    }
) }}


with daily_hourly as (
    select * from {{ ref('daily_location_weather') }}
)

select
    -- Primary Key & Grain
    {{ dbt_utils.generate_surrogate_key(['weather_location_id', 'observation_date_utc']) }} as historical_location_extreme_id,
    weather_location_id,
    observation_date_utc,

    -- Calendar & Season Attributes for Long-Term Trend Analysis
    extract('year' from observation_date_utc) as observation_year,
    extract('month' from observation_date_utc) as observation_month,
    strftime(observation_date_utc, '%B') as month_name,
    case
        when extract('month' from observation_date_utc) in (12, 1, 2) then 'Winter'
        when extract('month' from observation_date_utc) in (3, 4, 5) then 'Spring'
        when extract('month' from observation_date_utc) in (6, 7, 8) then 'Summer'
        else 'Fall'
    end as season,

    -- Location Context
    any_value(latitude) as latitude,
    any_value(longitude) as longitude,
    any_value(elevation_m) as elevation_m,
    any_value(elevation_ft) as elevation_ft,

    -- Worst Temperature Extremes (Coldest & Hottest)
    min(temperature_2m_c) as min_temp_c,
    max(temperature_2m_c) as max_temp_c,
    min(temperature_2m_f) as min_temp_f,
    max(temperature_2m_f) as max_temp_f,
    min(dew_point_2m_c) as min_dew_point_c,
    min(dew_point_2m_f) as min_dew_point_f,

    -- Worst Wind Extremes
    max(wind_speed_10m_kmh) as max_wind_speed_kmh,
    max(wind_speed_10m_mph) as max_wind_speed_mph,
    max(wind_gusts_10m_kmh) as max_wind_gust_kmh,
    max(wind_gusts_10m_mph) as max_wind_gust_mph,

    -- Worst Visibility
    min(visibility_m) as lowest_visibility_m,
    min(visibility_miles) as lowest_visibility_miles,

    -- Worst Precipitation, Snow & Humidity
    round(sum(precipitation_mm), 2) as total_precipitation_mm,
    round(sum(precipitation_in), 2) as total_precipitation_in,
    max(precipitation_mm) as max_hourly_precipitation_mm,
    round(sum(snowfall_cm), 2) as total_snowfall_cm,
    round(sum(snowfall_in), 2) as total_snowfall_in,
    max(snow_depth_m) as max_snow_depth_m,
    max(snow_depth_in) as max_snow_depth_in,
    max(relative_humidity_2m_pct) as max_relative_humidity_pct,

    -- Risk Score & Daily Hazard Summary
    max(hazard_risk_score) as max_hourly_hazard_risk_score,
    round(avg(hazard_risk_score), 1) as avg_hourly_hazard_risk_score,
    count(*) as observed_hours_count,
    sum(case when is_hazardous_driving then 1 else 0 end) as hazardous_driving_hours,
    sum(case when driving_hazard_severity = 'Caution' then 1 else 0 end) as caution_hours,
    sum(case when driving_hazard_severity = 'Severe' then 1 else 0 end) as severe_hours,
    max(case when is_hazardous_driving then 1 else 0 end) = 1 as had_hazardous_driving_conditions,
    case
        when max(hazard_risk_score) >= 10 then 'Severe'
        when max(hazard_risk_score) >= 5 then 'Caution'
        else 'Normal'
    end as worst_daily_hazard_severity,

    -- Audit timestamp (records when this dbt run wrote the batch)
    cast('{{ run_started_at }}' as timestamptz) as dbt_updated_at_utc

from daily_hourly
group by
    weather_location_id,
    observation_date_utc
