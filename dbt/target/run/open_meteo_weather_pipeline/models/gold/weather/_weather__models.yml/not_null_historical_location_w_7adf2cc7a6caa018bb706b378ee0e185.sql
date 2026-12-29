
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select max_hourly_hazard_risk_score
from "memory"."main"."historical_location_weather_extremes"
where max_hourly_hazard_risk_score is null



  
  
      
    ) dbt_internal_test