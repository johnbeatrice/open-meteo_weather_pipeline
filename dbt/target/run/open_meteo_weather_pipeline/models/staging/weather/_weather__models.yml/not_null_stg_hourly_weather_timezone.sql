
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select timezone
from "memory"."main"."stg_hourly_weather"
where timezone is null



  
  
      
    ) dbt_internal_test