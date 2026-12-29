
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select observation_date_utc
from "memory"."main"."historical_location_weather_extremes"
where observation_date_utc is null



  
  
      
    ) dbt_internal_test