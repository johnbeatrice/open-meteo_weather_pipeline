
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select snow_depth_m
from "memory"."main"."stg_hourly_weather"
where snow_depth_m is null



  
  
      
    ) dbt_internal_test