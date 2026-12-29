
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select season
from "memory"."main"."historical_location_weather_extremes"
where season is null



  
  
      
    ) dbt_internal_test