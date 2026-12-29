
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select visibility_m
from "memory"."main"."stg_hourly_weather"
where visibility_m is null



  
  
      
    ) dbt_internal_test