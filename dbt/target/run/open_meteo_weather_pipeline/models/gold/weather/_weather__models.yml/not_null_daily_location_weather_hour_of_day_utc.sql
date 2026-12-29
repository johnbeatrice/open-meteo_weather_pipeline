
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select hour_of_day_utc
from "memory"."main"."daily_location_weather"
where hour_of_day_utc is null



  
  
      
    ) dbt_internal_test