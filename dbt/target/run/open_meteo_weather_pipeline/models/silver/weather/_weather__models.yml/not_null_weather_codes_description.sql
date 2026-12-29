
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select description
from "memory"."main"."weather_codes"
where description is null



  
  
      
    ) dbt_internal_test