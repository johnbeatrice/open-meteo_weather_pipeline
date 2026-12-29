
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select historical_location_extreme_id
from "memory"."main"."historical_location_weather_extremes"
where historical_location_extreme_id is null



  
  
      
    ) dbt_internal_test