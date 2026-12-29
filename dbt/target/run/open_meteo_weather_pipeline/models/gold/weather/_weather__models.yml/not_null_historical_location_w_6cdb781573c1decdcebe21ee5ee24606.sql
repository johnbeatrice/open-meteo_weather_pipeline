
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select observed_hours_count
from "memory"."main"."historical_location_weather_extremes"
where observed_hours_count is null



  
  
      
    ) dbt_internal_test