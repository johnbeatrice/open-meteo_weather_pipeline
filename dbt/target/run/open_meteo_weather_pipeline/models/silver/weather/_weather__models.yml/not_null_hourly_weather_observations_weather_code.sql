
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select weather_code
from "memory"."main"."hourly_weather_observations"
where weather_code is null



  
  
      
    ) dbt_internal_test