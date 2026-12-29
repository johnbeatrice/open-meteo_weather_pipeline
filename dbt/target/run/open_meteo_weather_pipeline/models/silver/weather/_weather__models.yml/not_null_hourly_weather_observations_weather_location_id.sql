
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select weather_location_id
from "memory"."main"."hourly_weather_observations"
where weather_location_id is null



  
  
      
    ) dbt_internal_test