
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select wind_direction_10m_deg
from "memory"."main"."stg_hourly_weather"
where wind_direction_10m_deg is null



  
  
      
    ) dbt_internal_test