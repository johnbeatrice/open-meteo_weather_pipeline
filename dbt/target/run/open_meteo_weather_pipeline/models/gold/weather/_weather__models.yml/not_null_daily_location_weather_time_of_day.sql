
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select time_of_day
from "memory"."main"."daily_location_weather"
where time_of_day is null



  
  
      
    ) dbt_internal_test