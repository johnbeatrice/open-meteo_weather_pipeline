
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  select
    hourly_weather_observation_id,
    hazard_risk_score,
    is_hazardous_driving,
    driving_hazard_severity
from "memory"."main"."daily_location_weather"
where
    -- Boolean flag mismatch
    (hazard_risk_score >= 5 and is_hazardous_driving = false)
    or (hazard_risk_score < 5 and is_hazardous_driving = true)
    -- Severity bucket mismatch
    or (hazard_risk_score >= 10 and driving_hazard_severity != 'Severe')
    or (hazard_risk_score between 5 and 9 and driving_hazard_severity != 'Caution')
    or (hazard_risk_score < 5 and driving_hazard_severity != 'Normal')
  
  
      
    ) dbt_internal_test