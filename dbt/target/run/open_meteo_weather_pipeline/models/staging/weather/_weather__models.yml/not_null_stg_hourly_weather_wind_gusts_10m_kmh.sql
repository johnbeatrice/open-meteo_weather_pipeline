
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select wind_gusts_10m_kmh
from "memory"."main"."stg_hourly_weather"
where wind_gusts_10m_kmh is null



  
  
      
    ) dbt_internal_test