
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select had_hazardous_driving_conditions
from "memory"."main"."historical_location_weather_extremes"
where had_hazardous_driving_conditions is null



  
  
      
    ) dbt_internal_test