
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select hourly_weather_observation_id
from "memory"."main"."daily_location_weather"
where hourly_weather_observation_id is null



  
  
      
    ) dbt_internal_test