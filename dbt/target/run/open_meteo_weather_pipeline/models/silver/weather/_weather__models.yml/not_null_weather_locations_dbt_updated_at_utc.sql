
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select dbt_updated_at_utc
from "memory"."main"."weather_locations"
where dbt_updated_at_utc is null



  
  
      
    ) dbt_internal_test