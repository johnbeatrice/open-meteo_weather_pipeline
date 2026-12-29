
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select hourly_weather_observation_id
from "memory"."main"."hourly_weather_observations"
where hourly_weather_observation_id is null



  
  
      
    ) dbt_internal_test