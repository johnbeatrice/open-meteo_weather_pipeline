
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select temperature_2m_c
from "memory"."main"."stg_hourly_weather"
where temperature_2m_c is null



  
  
      
    ) dbt_internal_test