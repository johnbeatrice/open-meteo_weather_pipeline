
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select forecast_timestamp_utc
from "memory"."main"."stg_hourly_weather"
where forecast_timestamp_utc is null



  
  
      
    ) dbt_internal_test