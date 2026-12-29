
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select wmo_code
from "memory"."main"."weather_codes"
where wmo_code is null



  
  
      
    ) dbt_internal_test