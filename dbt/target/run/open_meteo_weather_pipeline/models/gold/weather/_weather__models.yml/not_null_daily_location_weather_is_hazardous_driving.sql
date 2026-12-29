
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select is_hazardous_driving
from "memory"."main"."daily_location_weather"
where is_hazardous_driving is null



  
  
      
    ) dbt_internal_test