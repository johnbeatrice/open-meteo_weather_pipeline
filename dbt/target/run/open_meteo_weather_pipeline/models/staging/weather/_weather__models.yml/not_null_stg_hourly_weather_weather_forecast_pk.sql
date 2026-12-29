
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select weather_forecast_pk
from "memory"."main"."stg_hourly_weather"
where weather_forecast_pk is null



  
  
      
    ) dbt_internal_test