
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  select
    historical_location_extreme_id,
    weather_location_id,
    observation_date_utc,
    min_temp_f,
    max_temp_f,
    observed_hours_count,
    caution_hours,
    severe_hours,
    hazardous_driving_hours
from "memory"."main"."historical_location_weather_extremes"
where
    min_temp_f > max_temp_f
    or (caution_hours + severe_hours) != hazardous_driving_hours
    or hazardous_driving_hours > observed_hours_count
  
  
      
    ) dbt_internal_test