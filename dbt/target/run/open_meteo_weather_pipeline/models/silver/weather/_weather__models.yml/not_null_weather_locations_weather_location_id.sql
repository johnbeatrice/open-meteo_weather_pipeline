
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select weather_location_id
from "memory"."main"."weather_locations"
where weather_location_id is null



  
  
      
    ) dbt_internal_test