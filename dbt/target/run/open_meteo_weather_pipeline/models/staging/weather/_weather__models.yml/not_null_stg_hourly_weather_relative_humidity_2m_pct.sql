
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select relative_humidity_2m_pct
from "memory"."main"."stg_hourly_weather"
where relative_humidity_2m_pct is null



  
  
      
    ) dbt_internal_test